import 'dart:convert';

import 'package:school_erp_server/src/models/student_registration.dart';

/// Shared normalization, eligibility matching, and installment schedule
/// builders for Chief Accountant fee structures and extra charges (e.g.
/// Boarding vs Day Scholar tuition, Day Scholar Transport installments).
class FeeStructureHelper {
  static const validChargeTypes = <String>{
    'TUITION',
    'BOARDING',
    'TRANSPORT',
    'EXAM',
    'UNIFORM',
    'ADMISSION',
    'OTHER',
  };

  /// Normalizes student type filters so `'DAY'` and `'DAY_SCHOLAR'` match
  /// identically, and `'ALL'` / empty returns `''` (matches every student).
  static String normalizeStudentType(String? raw) {
    final cleaned = (raw ?? '').trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
    return switch (cleaned) {
      '' || 'ALL' || 'ANY' => '',
      'DAY' || 'DAY_SCHOLAR' || 'DAYSCHOLAR' => 'DAY_SCHOLAR',
      'BOARDING' || 'BOARDER' => 'BOARDING',
      _ => cleaned,
    };
  }

  static String normalizeChargeType(String? raw) {
    final cleaned = (raw ?? '').trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
    if (validChargeTypes.contains(cleaned)) return cleaned;
    return 'TUITION';
  }

  /// Resolves the canonical charge category (`TUITION`, `BOARDING`, `TRANSPORT`,
  /// `EXAM`, `UNIFORM`, `ADMISSION`, `OTHER`) from a student fee charge payload.
  static String resolveChargeCategory(Map<String, dynamic> charge) {
    final explicitCat = (charge['feeCategory'] ?? charge['charge_type'] ?? '').toString().trim().toUpperCase();
    if (validChargeTypes.contains(explicitCat)) return explicitCat;

    final rawType = (charge['chargeType'] ?? '').toString().trim().toUpperCase();
    if (validChargeTypes.contains(rawType)) return rawType;

    final label = '${charge['label'] ?? ''}'.toLowerCase();
    if (label.contains('transport') || label.contains('bus')) return 'TRANSPORT';
    if (label.contains('boarding') || label.contains('hostel') || label.contains('dorm')) return 'BOARDING';
    if (label.contains('exam') || label.contains('necta')) return 'EXAM';
    if (label.contains('uniform') || label.contains('book')) return 'UNIFORM';
    if (label.contains('admission') || label.contains('registration')) return 'ADMISSION';
    if (rawType == 'ONE_TIME') return 'OTHER';
    return 'TUITION';
  }

  static String resolveInstallmentLabel(
    Map<String, dynamic> charge,
    Map<String, dynamic> installment, {
    int index = 0,
    int totalCount = 1,
  }) {
    final instLabel = '${installment['label'] ?? ''}'.trim();
    final chargeLabel = '${charge['label'] ?? ''}'.trim();
    if (instLabel.isNotEmpty) {
      if (chargeLabel.isNotEmpty && !instLabel.toLowerCase().contains(chargeLabel.toLowerCase())) {
        return '$chargeLabel — $instLabel';
      }
      return instLabel;
    }
    if (chargeLabel.isNotEmpty) {
      return totalCount > 1 ? '$chargeLabel — Installment ${index + 1}/$totalCount' : chargeLabel;
    }
    return totalCount > 1 ? 'Installment ${index + 1}/$totalCount' : 'School Fee';
  }

  static bool parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = '${value ?? ''}'.trim().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
  }

  static double parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('${value ?? ''}'.trim()) ?? 0.0;
  }

  static int parseInt(dynamic value, {int fallback = 1}) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse('${value ?? ''}'.trim()) ?? fallback;
  }

  static List<Map<String, dynamic>> parseRawInstallments(dynamic raw) {
    dynamic decoded = raw;
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = const [];
      }
    }
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static double _round2(double v) => (v * 100).roundToDouble() / 100.0;

  static String _isoDate(DateTime dt) {
    final utcDate = DateTime.utc(dt.year, dt.month, dt.day);
    return utcDate.toIso8601String().substring(0, 10);
  }

  static DateTime _parseDateOnlyUtc(String? raw, DateTime fallback) {
    final cleaned = (raw ?? '').trim();
    if (cleaned.length >= 10) {
      final parsed = DateTime.tryParse(cleaned.substring(0, 10));
      if (parsed != null) {
        return DateTime.utc(parsed.year, parsed.month, parsed.day);
      }
    }
    return DateTime.utc(fallback.year, fallback.month, fallback.day);
  }

  /// Builds normalized installment rows summing exactly to [totalAmount].
  static List<Map<String, dynamic>> buildInstallments({
    required double totalAmount,
    required String label,
    required String termLabel,
    int installmentCount = 1,
    List<dynamic>? customInstallments,
    String? firstDueDate,
    int intervalDays = 90,
    DateTime? baseDate,
  }) {
    final cleanTotal = _round2(totalAmount < 0 ? 0.0 : totalAmount);
    if (cleanTotal <= 0) return const [];

    final parsed = parseRawInstallments(customInstallments);
    final anchor = _parseDateOnlyUtc(firstDueDate, baseDate ?? DateTime.now().toUtc());
    final stepDays = intervalDays < 1 ? 30 : intervalDays;

    if (parsed.isNotEmpty) {
      final rawAmounts = parsed.map((p) => parseDouble(p['amount'] ?? p['amountTzs'])).toList();
      final rawPercents = parsed.map((p) => parseDouble(p['percent'])).toList();
      final sumAmounts = rawAmounts.fold<double>(0.0, (a, b) => a + (b > 0 ? b : 0));
      final sumPercents = rawPercents.fold<double>(0.0, (a, b) => a + (b > 0 ? b : 0));

      final count = parsed.length;
      final out = <Map<String, dynamic>>[];
      var assignedSoFar = 0.0;

      for (var i = 0; i < count; i++) {
        final item = parsed[i];
        final isLast = i == count - 1;
        double share;
        if (isLast) {
          share = _round2(cleanTotal - assignedSoFar);
        } else if (sumAmounts > 0) {
          share = _round2(cleanTotal * ((rawAmounts[i] > 0 ? rawAmounts[i] : 0) / sumAmounts));
        } else if (sumPercents > 0) {
          share = _round2(cleanTotal * ((rawPercents[i] > 0 ? rawPercents[i] : 0) / sumPercents));
        } else {
          share = _round2(cleanTotal / count);
        }
        if (share < 0) share = 0;
        assignedSoFar = _round2(assignedSoFar + share);

        final rawDue = '${item['dueDate'] ?? ''}'.trim();
        final dueDate = rawDue.length >= 10
            ? rawDue.substring(0, 10)
            : _isoDate(anchor.add(Duration(days: i * stepDays)));
        final instLabel = '${item['label'] ?? ''}'.trim().isNotEmpty
            ? '${item['label']}'.trim()
            : (count == 1 ? '$label ($termLabel)' : '$label — Installment ${i + 1}/$count');

        out.add({
          'installmentNo': i + 1,
          'label': instLabel,
          'amount': share,
          'dueDate': dueDate,
        });
      }
      return out;
    }

    final count = installmentCount.clamp(1, 12);
    final out = <Map<String, dynamic>>[];
    var assignedSoFar = 0.0;
    for (var i = 0; i < count; i++) {
      final isLast = i == count - 1;
      final share = isLast ? _round2(cleanTotal - assignedSoFar) : _round2(cleanTotal / count);
      assignedSoFar = _round2(assignedSoFar + share);
      final dueDate = _isoDate(anchor.add(Duration(days: i * stepDays)));
      final instLabel = count == 1
          ? '$label ($termLabel)'
          : '$label — Installment ${i + 1}/$count';
      out.add({
        'installmentNo': i + 1,
        'label': instLabel,
        'amount': share,
        'dueDate': dueDate,
      });
    }
    return out;
  }

  /// Normalizes both snake_case DB rows and camelCase in-memory fee structure
  /// records into a consistent API shape while retaining snake_case aliases
  /// expected by older clients/tests.
  static Map<String, dynamic> normalizeStructure(Map<String, dynamic> raw) {
    final name = '${raw['name'] ?? 'Term fees'}';
    final termLabel = '${raw['termLabel'] ?? raw['term_label'] ?? 'Term I'}';
    final className = (raw['className'] ?? raw['class_name'])?.toString();
    final studentTypeNorm = normalizeStudentType(
      (raw['studentType'] ?? raw['student_type'])?.toString(),
    );
    final chargeType = normalizeChargeType(
      (raw['chargeType'] ?? raw['charge_type'])?.toString(),
    );
    final requiresTransport = parseBool(raw['requiresTransport'] ?? raw['requires_transport']) ||
        chargeType == 'TRANSPORT';
    final amountTzs = parseDouble(raw['amountTzs'] ?? raw['amount_tzs']);
    final rawInstallments = parseRawInstallments(
      raw['installments'] ?? raw['installments_json'],
    );
    final parsedCount = parseInt(
      raw['installmentCount'] ?? raw['installment_count'],
      fallback: rawInstallments.isNotEmpty ? rawInstallments.length : 1,
    ).clamp(1, 12);

    final installments = rawInstallments.isNotEmpty
        ? buildInstallments(
            totalAmount: amountTzs,
            label: name,
            termLabel: termLabel,
            installmentCount: rawInstallments.length,
            customInstallments: rawInstallments,
          )
        : buildInstallments(
            totalAmount: amountTzs,
            label: name,
            termLabel: termLabel,
            installmentCount: parsedCount,
          );

    return {
      'id': raw['id'],
      'schoolId': raw['schoolId'] ?? raw['school_id'] ?? 'sch-1',
      'name': name,
      'className': className != null && className.trim().isNotEmpty ? className.trim() : null,
      'studentType': studentTypeNorm.isEmpty ? null : studentTypeNorm,
      'chargeType': chargeType,
      'requiresTransport': requiresTransport,
      'amountTzs': amountTzs,
      'termLabel': termLabel,
      'installmentCount': installments.isNotEmpty ? installments.length : parsedCount,
      'installments': installments,
      'status': '${raw['status'] ?? 'ACTIVE'}'.toUpperCase(),
      'createdAt': raw['createdAt'] ?? raw['created_at']?.toString(),
    };
  }

  /// Checks whether [student] matches the fee structure eligibility filters:
  /// Active status, Class (when set), Boarding vs Day Scholar, and Transport.
  static bool matchesStudent(Map<String, dynamic> rawStructure, StudentRegistration student) {
    final structure = normalizeStructure(rawStructure);
    if (structure['status'] != 'ACTIVE') return false;

    final classFilter = (structure['className'] as String? ?? '').trim().toLowerCase();
    if (classFilter.isNotEmpty && student.className.trim().toLowerCase() != classFilter) {
      return false;
    }

    final typeFilter = normalizeStudentType(structure['studentType'] as String?);
    if (typeFilter.isNotEmpty) {
      final stType = normalizeStudentType(student.studentType);
      final stBoarding = normalizeStudentType(student.boardingStatus);
      if (stType != typeFilter && stBoarding != typeFilter) {
        return false;
      }
    }

    final reqTransport = parseBool(structure['requiresTransport']);
    if (reqTransport && !student.transportRequired) {
      return false;
    }

    return true;
  }

  /// Converts a fee structure into an entry suitable for `assignFinance` /
  /// `createInvoicesForStudentCharges` / batch enrollment.
  static Map<String, dynamic> toStudentFeeCharge(
    Map<String, dynamic> rawStructure, {
    double? overrideTotal,
    DateTime? baseDate,
  }) {
    final structure = normalizeStructure(rawStructure);
    final total = overrideTotal ?? parseDouble(structure['amountTzs']);
    final count = parseInt(structure['installmentCount']);
    final installments = buildInstallments(
      totalAmount: total,
      label: '${structure['name']}',
      termLabel: '${structure['termLabel']}',
      installmentCount: count,
      customInstallments: structure['installments'] as List<dynamic>?,
      baseDate: baseDate,
    );
    return {
      'id': structure['id'],
      'feeStructureId': structure['id'],
      'label': structure['name'],
      'chargeType': installments.length > 1 ? 'INSTALLMENT' : 'TERM',
      'feeCategory': structure['chargeType'],
      'studentType': structure['studentType'],
      'requiresTransport': structure['requiresTransport'],
      'termLabel': structure['termLabel'],
      'installmentCount': installments.length,
      'totalAmount': total,
      'installments': installments,
    };
  }
}
