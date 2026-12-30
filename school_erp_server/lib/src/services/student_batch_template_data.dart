import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/head_boarding_service.dart';
import 'package:school_erp_server/src/services/head_driver_service.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';

class ExcelTemplateEnhancer {
  static String columnLetter(int zeroBasedIndex) {
    var index = zeroBasedIndex;
    final chars = <String>[];
    while (index >= 0) {
      chars.add(String.fromCharCode(65 + (index % 26)));
      index = (index ~/ 26) - 1;
    }
    return chars.reversed.join();
  }

  static String excelSanitizeFormula(String cellRef) =>
      'SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(UPPER($cellRef)," ","_"),"/","_"),"-","_"),".","_")';

  static String _xmlEscapeText(String text) =>
      text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  static String _xmlEscapeAttr(String text) =>
      _xmlEscapeText(text).replaceAll('"', '&quot;');

  /// Injects frozen Row 1, OOXML `<dataValidations>`, and `<definedNames>` for `Options` ranges.
  static List<int> inject({
    required List<int> xlsxBytes,
    required String optionsSheetName,
    required List<TemplateOptionColumn> optionColumns,
    required int totalSchemaColumns,
    required String Function(int colIndex) fieldKeyAt,
    required String? Function(String fieldKey) validationFormulaFor,
    int lastValidationRow = 500,
  }) {
    final archive = ZipDecoder().decodeBytes(xlsxBytes);
    final updated = Archive();

    final definedNamesXml = StringBuffer();
    for (var colIdx = 0; colIdx < optionColumns.length; colIdx++) {
      final col = optionColumns[colIdx];
      final defName = col.definedName;
      if (defName == null || defName.isEmpty || col.values.isEmpty) continue;
      final optCol = columnLetter(colIdx);
      final endRow = col.values.length + 1;
      definedNamesXml.write(
        '<definedName name="${_xmlEscapeAttr(defName)}">'
        '$optionsSheetName!\$$optCol\$2:\$$optCol\$$endRow'
        '</definedName>',
      );
    }

    final validations = StringBuffer();
    var validationCount = 0;
    for (var colIdx = 0; colIdx < totalSchemaColumns; colIdx++) {
      final key = fieldKeyAt(colIdx);
      final formula = validationFormulaFor(key);
      if (formula == null) continue;

      final colLetter = columnLetter(colIdx);
      validations.write(
        '<dataValidation type="list" allowBlank="1" showInputMessage="1" showErrorMessage="1" errorStyle="warning" '
        'promptTitle="Choose ${_xmlEscapeAttr(key)}" prompt="Select an option from the dropdown list." '
        'sqref="${colLetter}2:$colLetter$lastValidationRow">'
        '<formula1>${_xmlEscapeText(formula)}</formula1>'
        '</dataValidation>',
      );
      validationCount++;
    }

    for (final file in archive) {
      if (file.name == 'xl/worksheets/sheet1.xml') {
        var xml = utf8.decode(file.content as List<int>);
        xml = xml.replaceFirst(
          RegExp(r'<sheetViews>.*?</sheetViews>'),
          '<sheetViews><sheetView tabSelected="1" workbookViewId="0">'
          '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
          '<selection pane="bottomLeft" activeCell="A2" sqref="A2"/>'
          '</sheetView></sheetViews>',
        );
        if (validationCount > 0) {
          xml = xml.replaceFirst(
            '</sheetData>',
            '</sheetData><dataValidations count="$validationCount">$validations</dataValidations>',
          );
        }
        final outBytes = utf8.encode(xml);
        updated.addFile(ArchiveFile(file.name, outBytes.length, outBytes));
      } else if (file.name == 'xl/workbook.xml' && definedNamesXml.isNotEmpty) {
        var xml = utf8.decode(file.content as List<int>);
        final block = '<definedNames>$definedNamesXml</definedNames>';
        if (xml.contains('<definedNames/>')) {
          xml = xml.replaceFirst('<definedNames/>', block);
        } else if (xml.contains('</definedNames>')) {
          xml = xml.replaceFirst('</definedNames>', '$definedNamesXml</definedNames>');
        } else {
          xml = xml.replaceFirst('</sheets>', '</sheets>$block');
        }
        final outBytes = utf8.encode(xml);
        updated.addFile(ArchiveFile(file.name, outBytes.length, outBytes));
      } else {
        updated.addFile(file);
      }
    }

    return ZipEncoder().encode(updated) ?? xlsxBytes;
  }
}

class TemplateOptionColumn {
  const TemplateOptionColumn({
    required this.header,
    required this.values,
    this.definedName,
  });

  final String header;
  final List<String> values;
  final String? definedName;
}

class BatchTemplateLookupContext {
  BatchTemplateLookupContext({
    required this.classes,
    required this.streams,
    this.academicUnits = const ['LOWER', 'SECONDARY'],
    this.divisions = const ['PRE_PRIMARY', 'PRIMARY', 'SECONDARY', 'A_LEVEL'],
    this.studentTypes = const ['DAY_SCHOLAR', 'BOARDING'],
    this.transportOptions = const ['NO', 'YES'],
    this.boardingEnabled = true,
    this.transportEnabled = true,
    required this.buses,
    required this.drivers,
    required this.routes,
    required this.stops,
    required this.busToDrivers,
    required this.busToRoutes,
    required this.driverToBuses,
    required this.driverToRoutes,
    required this.routeToStops,
    required this.dormitories,
    required this.matrons,
    required this.rooms,
    required this.beds,
    required this.dormToMatrons,
    required this.dormToRooms,
    required this.dormToBeds,
  });

  final List<String> classes;
  final List<String> streams;
  final List<String> academicUnits;
  final List<String> divisions;
  final List<String> studentTypes;
  final List<String> transportOptions;
  final bool boardingEnabled;
  final bool transportEnabled;
  final List<String> buses;
  final List<String> drivers;
  final List<String> routes;
  final List<String> stops;
  final Map<String, List<String>> busToDrivers;
  final Map<String, List<String>> busToRoutes;
  final Map<String, List<String>> driverToBuses;
  final Map<String, List<String>> driverToRoutes;
  final Map<String, List<String>> routeToStops;

  final List<String> dormitories;
  final List<String> matrons;
  final List<String> rooms;
  final List<String> beds;
  final Map<String, List<String>> dormToMatrons;
  final Map<String, List<String>> dormToRooms;
  final Map<String, List<String>> dormToBeds;

  /// Resolves missing transport fields when a user uploads only bus, driver, or route.
  void resolveTransport({
    required String vehicle,
    required String driver,
    required String route,
    required void Function({String? vehicle, String? driver, String? route}) apply,
  }) {
    var resolvedVehicle = vehicle.trim();
    var resolvedDriver = driver.trim();
    var resolvedRoute = route.trim();

    if (resolvedVehicle.isNotEmpty && resolvedDriver.isEmpty) {
      final list = busToDrivers[resolvedVehicle];
      if (list != null && list.isNotEmpty) resolvedDriver = list.first;
    }
    if (resolvedDriver.isNotEmpty && resolvedVehicle.isEmpty) {
      final list = driverToBuses[resolvedDriver];
      if (list != null && list.isNotEmpty) resolvedVehicle = list.first;
    }
    if (resolvedVehicle.isNotEmpty && resolvedRoute.isEmpty) {
      final list = busToRoutes[resolvedVehicle];
      if (list != null && list.isNotEmpty) resolvedRoute = list.first;
    }
    if (resolvedDriver.isNotEmpty && resolvedRoute.isEmpty) {
      final list = driverToRoutes[resolvedDriver];
      if (list != null && list.isNotEmpty) resolvedRoute = list.first;
    }
    if (resolvedRoute.isNotEmpty) {
      if (resolvedVehicle.isEmpty) {
        for (final entry in busToRoutes.entries) {
          if (entry.value.contains(resolvedRoute)) {
            resolvedVehicle = entry.key;
            break;
          }
        }
      }
      if (resolvedDriver.isEmpty) {
        for (final entry in driverToRoutes.entries) {
          if (entry.value.contains(resolvedRoute)) {
            resolvedDriver = entry.key;
            break;
          }
        }
      }
    }
    apply(
      vehicle: resolvedVehicle.isEmpty ? null : resolvedVehicle,
      driver: resolvedDriver.isEmpty ? null : resolvedDriver,
      route: resolvedRoute.isEmpty ? null : resolvedRoute,
    );
  }

  /// Resolves default assigned matron when dormitory is specified without matron.
  String? resolveMatronForDormitory(String dormitory) {
    final trimmed = dormitory.trim();
    if (trimmed.isEmpty) return null;
    final list = dormToMatrons[trimmed];
    if (list != null && list.isNotEmpty) return list.first;
    return null;
  }

  static Future<BatchTemplateLookupContext> load({
    required String schoolId,
    HeadDriverService? headDriver,
    HeadBoardingService? headBoarding,
    HrService? hr,
    CatalogStore? catalog,
    SchoolConfigRepository? schoolConfig,
  }) async {
    final classSet = <String>{};
    final streamSet = <String>{'A', 'B', 'C', 'D', 'E'};
    SchoolStructure? structure;
    if (schoolConfig != null && schoolId.isNotEmpty) {
      try {
        structure = await schoolConfig.getSchoolStructure(schoolId);
        if (structure == null) {
          final school = await schoolConfig.getSchool(schoolId);
          if (school != null) {
            structure = SchoolStructure.fromType(
              id: 'cfg-$schoolId',
              schoolId: schoolId,
              type: school.structureType,
              boardingEnabled: true,
              transportEnabled: true,
              createdAt: DateTime.now().toUtc().toIso8601String(),
            );
          }
        }
        final configuredClasses = await schoolConfig.listClasses(schoolId);
        for (final c in configuredClasses) {
          if (c.isActive && c.className.trim().isNotEmpty) {
            classSet.add(c.className.trim());
          }
        }
      } catch (_) {}
    }
    if (classSet.isEmpty && structure != null) {
      classSet.addAll(SchoolStructureCatalog.enabledLevelNames(structure));
    }
    if (classSet.isEmpty) {
      classSet.addAll(defaultClasses);
    }

    final academicUnits = structure != null
        ? <String>[
            if (structure.prePrimaryEnabled || structure.primaryEnabled) 'LOWER',
            if (structure.secondaryEnabled || structure.aLevelEnabled) 'SECONDARY',
          ]
        : const <String>['LOWER', 'SECONDARY'];
    final divisions = structure != null
        ? <String>[
            if (structure.prePrimaryEnabled) 'PRE_PRIMARY',
            if (structure.primaryEnabled) 'PRIMARY',
            if (structure.secondaryEnabled) 'SECONDARY',
            if (structure.aLevelEnabled) 'A_LEVEL',
          ]
        : const <String>['PRE_PRIMARY', 'PRIMARY', 'SECONDARY', 'A_LEVEL'];
    final boardingEnabled = structure?.boardingEnabled ?? true;
    final transportEnabled = structure?.transportEnabled ?? true;
    final studentTypes = <String>[
      'DAY_SCHOLAR',
      if (boardingEnabled) 'BOARDING',
    ];
    final transportOptions = <String>[
      'NO',
      if (transportEnabled) 'YES',
    ];

    // Load Transport (live vehicles, drivers, routes + Chalinze Pwani base routes).
    final busById = <String, String>{};
    final driverById = <String, String>{};
    final busList = <String>{};
    final driverList = <String>{};
    final routeNames = <String>{};
    final allStops = <String>{};
    final busToDrivers = <String, Set<String>>{};
    final driverToBuses = <String, Set<String>>{};
    final busToRoutes = <String, Set<String>>{};
    final driverToRoutes = <String, Set<String>>{};
    final routeToStops = <String, Set<String>>{};

    if (boardingEnabled && catalog != null && schoolId.isNotEmpty) {
      try {
        for (final rec in await catalog.listForSchool('vehicles', schoolId)) {
          final f = rec.fields;
          final plate = '${f['plateNumber'] ?? f['plate'] ?? f['registrationNumber'] ?? f['name'] ?? ''}'.trim();
          if (plate.isEmpty) continue;
          busById[rec.id] = plate;
          busList.add(plate);
          final assignedDrv = '${f['assignedDriverName'] ?? f['driverName'] ?? f['driver'] ?? ''}'.trim();
          if (assignedDrv.isNotEmpty) {
            driverList.add(assignedDrv);
            busToDrivers.putIfAbsent(plate, () => <String>{}).add(assignedDrv);
            driverToBuses.putIfAbsent(assignedDrv, () => <String>{}).add(plate);
          }
          final assignedRoute = '${f['assignedRoute'] ?? f['route'] ?? f['routeName'] ?? ''}'.trim();
          if (assignedRoute.isNotEmpty) {
            routeNames.add(assignedRoute);
            busToRoutes.putIfAbsent(plate, () => <String>{}).add(assignedRoute);
          }
        }
        for (final rec in await catalog.listForSchool('transport-drivers', schoolId)) {
          final f = rec.fields;
          final name = '${f['fullName'] ?? f['name'] ?? ''}'.trim();
          if (name.isEmpty) continue;
          driverById[rec.id] = name;
          driverList.add(name);
          final vId = '${f['assignedVehicleId'] ?? f['vehicleId'] ?? ''}'.trim();
          final vPlate = '${f['assignedVehiclePlate'] ?? f['vehiclePlate'] ?? busById[vId] ?? ''}'.trim();
          if (vPlate.isNotEmpty) {
            busList.add(vPlate);
            busToDrivers.putIfAbsent(vPlate, () => <String>{}).add(name);
            driverToBuses.putIfAbsent(name, () => <String>{}).add(vPlate);
          }
          final rName = '${f['assignedRouteName'] ?? f['route'] ?? ''}'.trim();
          if (rName.isNotEmpty) {
            routeNames.add(rName);
            driverToRoutes.putIfAbsent(name, () => <String>{}).add(rName);
          }
        }
      } catch (_) {}
    }

    if (!transportEnabled) {
      busList
        ..clear()
        ..add('Not enabled for school');
      driverList
        ..clear()
        ..add('Not enabled for school');
      routeNames
        ..clear()
        ..add('Not enabled for school');
      allStops
        ..clear()
        ..add('Not enabled for school');
      busToDrivers.clear();
      driverToBuses.clear();
      busToRoutes.clear();
      driverToRoutes.clear();
      routeToStops.clear();
    } else if (headDriver != null) {
      try {
        for (final v in await headDriver.listVehicles()) {
          if (v.plateNumber.trim().isEmpty) continue;
          busById.putIfAbsent(v.id, () => v.plateNumber.trim());
          busList.add(v.plateNumber.trim());
        }
        for (final d in await headDriver.listDrivers()) {
          if (d.fullName.trim().isEmpty) continue;
          driverById.putIfAbsent(d.id, () => d.fullName.trim());
          driverList.add(d.fullName.trim());
        }
        for (final r in await headDriver.listRoutes()) {
          final rName = r.name.trim();
          if (rName.isEmpty) continue;
          routeNames.add(rName);
          final stops = r.pickupLocations.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
          if (stops.isNotEmpty) {
            allStops.addAll(stops);
            routeToStops.putIfAbsent(rName, () => <String>{}).addAll(stops);
          }
          final vPlate = busById[r.assignedVehicleId ?? ''] ?? (r.assignedVehicleId ?? '').trim();
          final dName = driverById[r.assignedDriverId ?? ''] ?? (r.assignedDriverId ?? '').trim();
          if (vPlate.isNotEmpty && busList.contains(vPlate)) {
            busToRoutes.putIfAbsent(vPlate, () => <String>{}).add(rName);
            if (dName.isNotEmpty && driverList.contains(dName)) {
              busToDrivers.putIfAbsent(vPlate, () => <String>{}).add(dName);
              driverToBuses.putIfAbsent(dName, () => <String>{}).add(vPlate);
            }
          }
          if (dName.isNotEmpty && driverList.contains(dName)) {
            driverToRoutes.putIfAbsent(dName, () => <String>{}).add(rName);
          }
        }
      } catch (_) {}
    }

    if (boardingEnabled && catalog != null && schoolId.isNotEmpty) {
      try {
        for (final rec in await catalog.listForSchool('routes', schoolId)) {
          final f = rec.fields;
          final rName = '${f['name'] ?? ''}'.trim();
          if (rName.isEmpty) continue;
          routeNames.add(rName);
          final pickups = (f['pickupLocations'] as List<dynamic>? ?? const [])
              .map((e) => '$e'.trim())
              .where((e) => e.isNotEmpty);
          for (final stop in pickups) {
            allStops.add(stop);
            routeToStops.putIfAbsent(rName, () => <String>{}).add(stop);
          }
          final vId = '${f['assignedVehicleId'] ?? f['vehiclePlate'] ?? f['vehicle'] ?? ''}'.trim();
          final dId = '${f['assignedDriverId'] ?? f['driverName'] ?? f['driver'] ?? ''}'.trim();
          final vPlate = busById[vId] ?? (busList.contains(vId) ? vId : '');
          final dName = driverById[dId] ?? (driverList.contains(dId) ? dId : '');
          if (vPlate.isNotEmpty) {
            busToRoutes.putIfAbsent(vPlate, () => <String>{}).add(rName);
            if (dName.isNotEmpty) {
              busToDrivers.putIfAbsent(vPlate, () => <String>{}).add(dName);
              driverToBuses.putIfAbsent(dName, () => <String>{}).add(vPlate);
            }
          }
          if (dName.isNotEmpty) {
            driverToRoutes.putIfAbsent(dName, () => <String>{}).add(rName);
          }
        }
      } catch (_) {}
    }

    // Load HR employees for additional drivers and matrons/patrons.
    final hrDrivers = <String>{};
    final hrMatrons = <String>{};
    if (hr != null && schoolId.isNotEmpty) {
      try {
        for (final emp in await hr.listEmployees(schoolId)) {
          final fullName = '${emp['fullName'] ?? emp['name'] ?? ''}'.trim();
          if (fullName.isEmpty) continue;
          final roleText = '${emp['roleCode'] ?? ''} ${emp['roleTitle'] ?? ''} ${emp['position'] ?? ''} ${emp['department'] ?? ''}'.toLowerCase();
          if (roleText.contains('driver')) {
            hrDrivers.add(fullName);
          }
          if (roleText.contains('matron') || roleText.contains('patron') || roleText.contains('boarding')) {
            hrMatrons.add(fullName);
          }
        }
      } catch (_) {}
    }

    if (transportEnabled) {
      driverList.addAll(hrDrivers);

      // Ensure Chalinze, Pwani routes & pickups are present when no custom school routes exist (or add unassigned stops).
      if (routeNames.isEmpty) {
        for (final entry in chalinzeBaseRoutes.entries) {
          routeNames.add(entry.key);
          allStops.addAll(entry.value);
          routeToStops.putIfAbsent(entry.key, () => <String>{}).addAll(entry.value);
        }
      } else {
        for (final rName in routeNames) {
          routeToStops.putIfAbsent(rName, () => <String>{});
          if (routeToStops[rName]!.isEmpty && chalinzeBaseRoutes.containsKey(rName)) {
            routeToStops[rName]!.addAll(chalinzeBaseRoutes[rName]!);
            allStops.addAll(chalinzeBaseRoutes[rName]!);
          }
        }
      }
      if (allStops.isEmpty) {
        for (final stops in chalinzeBaseRoutes.values) {
          allStops.addAll(stops);
        }
      }
      if (busList.isEmpty) {
        busList.addAll(defaultChalinzeBuses);
      }
      if (driverList.isEmpty) {
        driverList.addAll(defaultChalinzeDrivers);
      }
    } else {
      busList
        ..clear()
        ..add('Not enabled for school');
      driverList
        ..clear()
        ..add('Not enabled for school');
      routeNames
        ..clear()
        ..add('Not enabled for school');
      allStops
        ..clear()
        ..add('Not enabled for school');
      busToDrivers.clear();
      driverToBuses.clear();
      busToRoutes.clear();
      driverToRoutes.clear();
      routeToStops.clear();
    }

    // Link unassigned buses/drivers cleanly so choosing either always yields available routes/counterparts.
    final resolvedBuses = busList.toList();
    final resolvedDrivers = driverList.toList();
    final resolvedRoutes = routeNames.toList();
    for (final bus in resolvedBuses) {
      busToDrivers.putIfAbsent(bus, () => <String>{});
      if (busToDrivers[bus]!.isEmpty) busToDrivers[bus]!.addAll(resolvedDrivers);
      busToRoutes.putIfAbsent(bus, () => <String>{});
      if (busToRoutes[bus]!.isEmpty) busToRoutes[bus]!.addAll(resolvedRoutes);
    }
    for (final drv in resolvedDrivers) {
      driverToBuses.putIfAbsent(drv, () => <String>{});
      if (driverToBuses[drv]!.isEmpty) driverToBuses[drv]!.addAll(resolvedBuses);
      driverToRoutes.putIfAbsent(drv, () => <String>{});
      if (driverToRoutes[drv]!.isEmpty) driverToRoutes[drv]!.addAll(resolvedRoutes);
    }
    for (final rte in resolvedRoutes) {
      routeToStops.putIfAbsent(rte, () => <String>{});
      if (routeToStops[rte]!.isEmpty) routeToStops[rte]!.addAll(allStops);
    }

    // Load Boarding (dormitories, matrons/patrons, rooms, beds).
    final dormList = <String>{};
    final dormIdToName = <String, String>{};
    final matronList = <String>{...hrMatrons};
    final roomList = <String>{};
    final bedList = <String>{...defaultBeds};
    final dormToMatrons = <String, Set<String>>{};
    final dormToRooms = <String, Set<String>>{};
    final dormToBeds = <String, Set<String>>{};

    if (!boardingEnabled) {
      dormList
        ..clear()
        ..add('Day school only');
      matronList
        ..clear()
        ..add('Day school only');
      roomList
        ..clear()
        ..add('Day school only');
      bedList
        ..clear()
        ..add('Day school only');
      dormToMatrons.clear();
      dormToRooms.clear();
      dormToBeds.clear();
    } else if (headBoarding != null) {
      try {
        for (final h in await headBoarding.listHostels()) {
          final name = h.name.trim();
          if (name.isEmpty) continue;
          dormList.add(name);
          dormIdToName[h.id] = name;
        }
        for (final rm in await headBoarding.listRooms()) {
          final rNum = rm.roomNumber.trim();
          if (rNum.isEmpty) continue;
          roomList.add(rNum);
          final dName = dormIdToName[rm.hostelId];
          if (dName != null && dName.isNotEmpty) {
            dormToRooms.putIfAbsent(dName, () => <String>{}).add(rNum);
          }
        }
        for (final alloc in await headBoarding.listAllocations()) {
          final bNum = alloc.bedNumber.trim();
          if (bNum.isNotEmpty) {
            bedList.add(bNum);
            if (alloc.hostelName.trim().isNotEmpty) {
              dormToBeds.putIfAbsent(alloc.hostelName.trim(), () => <String>{}).add(bNum);
            }
          }
        }
      } catch (_) {}
    }

    if (boardingEnabled && catalog != null && schoolId.isNotEmpty) {
      try {
        for (final resource in const ['dormitories', 'hostels']) {
          for (final rec in await catalog.listForSchool(resource, schoolId)) {
            final f = rec.fields;
            final name = '${f['name'] ?? f['hostelName'] ?? f['dormitory'] ?? ''}'.trim();
            if (name.isEmpty) continue;
            dormList.add(name);
            dormIdToName[rec.id] = name;
            final matron = '${f['matron'] ?? f['matronName'] ?? f['patron'] ?? f['guardianName'] ?? ''}'.trim();
            if (matron.isNotEmpty) {
              matronList.add(matron);
              dormToMatrons.putIfAbsent(name, () => <String>{}).add(matron);
            }
          }
        }
        for (final rec in await catalog.listForSchool('hostel-rooms', schoolId)) {
          final f = rec.fields;
          final roomNo = '${f['roomNumber'] ?? f['room'] ?? f['name'] ?? ''}'.trim();
          if (roomNo.isEmpty) continue;
          roomList.add(roomNo);
          final hId = '${f['hostelId'] ?? ''}'.trim();
          final dName = '${f['hostelName'] ?? f['dormitory'] ?? dormIdToName[hId] ?? ''}'.trim();
          if (dName.isNotEmpty) {
            dormToRooms.putIfAbsent(dName, () => <String>{}).add(roomNo);
          }
        }
      } catch (_) {}
    }

    if (boardingEnabled) {
      if (dormList.isEmpty) dormList.addAll(defaultDormitories);
      if (matronList.isEmpty) matronList.addAll(defaultMatrons);
      if (roomList.isEmpty) roomList.addAll(defaultRooms);
    }

    final resolvedDorms = dormList.toList();
    final resolvedMatrons = matronList.toList();
    final resolvedRooms = roomList.toList();
    final resolvedBeds = bedList.toList();

    for (final dorm in resolvedDorms) {
      dormToMatrons.putIfAbsent(dorm, () => <String>{});
      if (dormToMatrons[dorm]!.isEmpty) dormToMatrons[dorm]!.addAll(resolvedMatrons);
      dormToRooms.putIfAbsent(dorm, () => <String>{});
      if (dormToRooms[dorm]!.isEmpty) dormToRooms[dorm]!.addAll(resolvedRooms);
      dormToBeds.putIfAbsent(dorm, () => <String>{});
      dormToBeds[dorm]!.addAll(resolvedBeds);
    }

    return BatchTemplateLookupContext(
      classes: classSet.toList(),
      streams: streamSet.toList(),
      academicUnits: academicUnits.isEmpty ? const ['LOWER', 'SECONDARY'] : academicUnits,
      divisions: divisions.isEmpty ? const ['PRIMARY'] : divisions,
      studentTypes: studentTypes,
      transportOptions: transportOptions,
      boardingEnabled: boardingEnabled,
      transportEnabled: transportEnabled,
      buses: resolvedBuses,
      drivers: resolvedDrivers,
      routes: resolvedRoutes,
      stops: allStops.toList(),
      busToDrivers: {for (final e in busToDrivers.entries) e.key: e.value.toList()},
      busToRoutes: {for (final e in busToRoutes.entries) e.key: e.value.toList()},
      driverToBuses: {for (final e in driverToBuses.entries) e.key: e.value.toList()},
      driverToRoutes: {for (final e in driverToRoutes.entries) e.key: e.value.toList()},
      routeToStops: {for (final e in routeToStops.entries) e.key: e.value.toList()},
      dormitories: resolvedDorms,
      matrons: resolvedMatrons,
      rooms: resolvedRooms,
      beds: resolvedBeds,
      dormToMatrons: {for (final e in dormToMatrons.entries) e.key: e.value.toList()},
      dormToRooms: {for (final e in dormToRooms.entries) e.key: e.value.toList()},
      dormToBeds: {for (final e in dormToBeds.entries) e.key: e.value.toList()},
    );
  }

  /// Excel Defined Name sanitizer matching 4-character SUBSTITUTE expressions in formulas.
  static String sanitizeDefinedKey(String prefix, String raw) {
    final cleaned = raw
        .trim()
        .toUpperCase()
        .replaceAll(' ', '_')
        .replaceAll('/', '_')
        .replaceAll('-', '_')
        .replaceAll('.', '_')
        .replaceAll(RegExp(r'[^A-Z0-9_]'), '_');
    return '$prefix$cleaned';
  }

  /// Builds the ordered columns of the `Options` sheet so every static and cascading dropdown has a named range.
  List<TemplateOptionColumn> buildOptionColumns() {
    final allDistricts = <String>[
      for (final dList in regionDistricts.values) ...dList,
    ];
    final districtsWithWards = districtWards.keys.toList();
    final allWards = <String>{
      for (final wList in districtWards.values) ...wList,
    }.toList();
    final wardsWithStreets = chalinzeWardVillages.keys.toList();
    final allStreets = <String>{
      for (final sList in chalinzeWardVillages.values) ...sList,
    }.toList();

    final cols = <TemplateOptionColumn>[
      TemplateOptionColumn(header: 'gender', values: const ['MALE', 'FEMALE'], definedName: 'O_GEN'),
      TemplateOptionColumn(header: 'nationality', values: nationalities, definedName: 'O_NAT'),
      TemplateOptionColumn(
        header: 'religion',
        values: const ['Christianity', 'Islam', 'Hinduism', 'Traditional', 'Other'],
        definedName: 'O_REL',
      ),
      TemplateOptionColumn(
        header: 'bloodGroup',
        values: const ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'UNKNOWN'],
        definedName: 'O_BLD',
      ),
      TemplateOptionColumn(
        header: 'academicUnit',
        values: academicUnits,
        definedName: 'O_UNI',
      ),
      TemplateOptionColumn(
        header: 'division',
        values: divisions,
        definedName: 'O_DIV',
      ),
      TemplateOptionColumn(header: 'className', values: classes, definedName: 'O_CLS'),
      TemplateOptionColumn(header: 'streamName', values: streams, definedName: 'O_STM'),
      TemplateOptionColumn(header: 'studentType', values: studentTypes, definedName: 'O_TYP'),
      TemplateOptionColumn(
        header: 'transferStatus',
        values: const ['NO', 'YES', 'NOT_APPLICABLE', 'PENDING', 'APPROVED'],
        definedName: 'O_TRF',
      ),
      TemplateOptionColumn(header: 'region', values: regionDistricts.keys.toList(), definedName: 'O_REG'),
      TemplateOptionColumn(header: 'dayScholarRegion', values: const ['Pwani'], definedName: 'O_REG_PW'),
      TemplateOptionColumn(header: 'allDistricts', values: allDistricts, definedName: 'O_DST'),
      TemplateOptionColumn(header: 'districtsWithWards', values: districtsWithWards, definedName: 'O_W_D'),
      TemplateOptionColumn(header: 'allWards', values: allWards, definedName: 'O_WRD'),
      TemplateOptionColumn(header: 'wardsWithStreets', values: wardsWithStreets, definedName: 'O_S_W'),
      TemplateOptionColumn(header: 'allStreets', values: allStreets, definedName: 'O_STR'),
      TemplateOptionColumn(header: 'fatherLivingStatus', values: const ['ALIVE', 'DECEASED'], definedName: 'O_FLV'),
      TemplateOptionColumn(header: 'motherLivingStatus', values: const ['ALIVE', 'DECEASED'], definedName: 'O_MLV'),
      TemplateOptionColumn(
        header: 'primaryContact',
        values: const ['FATHER', 'MOTHER', 'GUARDIAN'],
        definedName: 'O_PRM',
      ),
      TemplateOptionColumn(header: 'transportRequired', values: transportOptions, definedName: 'O_YN'),
      TemplateOptionColumn(header: 'vehicle', values: buses, definedName: 'O_B'),
      TemplateOptionColumn(header: 'driver', values: drivers, definedName: 'O_D'),
      TemplateOptionColumn(header: 'route', values: routes, definedName: 'O_R'),
      TemplateOptionColumn(header: 'pickupPoint', values: stops, definedName: 'O_S'),
      TemplateOptionColumn(header: 'dormitory', values: dormitories, definedName: 'O_DRM'),
      TemplateOptionColumn(header: 'matron', values: matrons, definedName: 'O_MAT'),
      TemplateOptionColumn(header: 'room', values: rooms, definedName: 'O_HRM'),
      TemplateOptionColumn(header: 'bed', values: beds, definedName: 'O_HBD'),
    ];

    void addDependent(String prefix, Map<String, List<String>> mapping) {
      final seenNames = <String>{for (final c in cols) if (c.definedName != null) c.definedName!};
      for (final entry in mapping.entries) {
        if (entry.value.isEmpty) continue;
        final defName = sanitizeDefinedKey(prefix, entry.key);
        if (seenNames.contains(defName)) continue;
        seenNames.add(defName);
        cols.add(TemplateOptionColumn(header: '$prefix${entry.key}', values: entry.value, definedName: defName));
      }
    }

    addDependent('RG_', regionDistricts);
    addDependent('DW_', districtWards);
    addDependent('WS_', chalinzeWardVillages);
    addDependent('BD_', busToDrivers);
    addDependent('BR_', busToRoutes);
    addDependent('DB_', driverToBuses);
    addDependent('DR_', driverToRoutes);
    addDependent('RS_', routeToStops);
    addDependent('HM_', dormToMatrons);
    addDependent('HR_', dormToRooms);
    addDependent('HB_', dormToBeds);

    return cols;
  }

  static const List<String> nationalities = [
    'Tanzanian',
    'Kenyan',
    'Ugandan',
    'Rwandan',
    'Burundian',
    'Congolese (DRC)',
    'Malawian',
    'Zambian',
    'Mozambican',
    'Sudanese',
    'Somali',
    'Ethiopian',
    'South African',
    'Nigerian',
    'Indian',
    'British',
    'American',
    'Other',
  ];

  static const List<String> defaultClasses = [
    'Baby Class',
    'Middle Class',
    'Pre-Unit',
    'Pre-Primary',
    'Standard I',
    'Standard II',
    'Standard III',
    'Standard IV',
    'Standard V',
    'Standard VI',
    'Standard VII',
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
    'Form 6',
  ];

  static const Map<String, List<String>> chalinzeBaseRoutes = {
    'Chalinze Town - Bwilingu - Mboga': [
      'Chalinze Junction',
      'Bwilingu Mjini',
      'Sokoni',
      'Stendi Mpya',
      'Mdaula',
      'Mboga',
    ],
    'Chalinze - Msoga - Lugoba': [
      'Chalinze Stendi',
      'Msoga',
      'Diozile',
      'Mindukene',
      'Lugoba',
    ],
    'Chalinze - Vigwaza - Ruvu Darajani': [
      'Chalinze Junction',
      'Mdaula',
      'Vigwaza',
      'Buyuni',
      'Ruvu Darajani',
    ],
    'Chalinze - Msata - Bagamoyo Rd': [
      'Chalinze Junction',
      'Mazizi',
      'Msata',
      'Kihangaiko',
      'Pongwe Msungura',
    ],
    'Chalinze - Pera - Ubenazomozi': [
      'Chalinze Junction',
      'Pera',
      'Kiboga',
      'Ubenazomozi',
      'Magindu',
    ],
    'Chalinze - Kiwangwa - Miono': [
      'Chalinze Stendi',
      'Fukayosi',
      'Kiwangwa',
      'Masugulu',
      'Miono',
    ],
  };

  static const List<String> defaultChalinzeBuses = ['Add Bus in Transport Module'];
  static const List<String> defaultChalinzeDrivers = ['Add Driver in Transport/HR'];
  static const List<String> defaultDormitories = [
    'Girls Hostel A',
    'Girls Hostel B',
    'Boys Hostel A',
    'Boys Hostel B',
  ];
  static const List<String> defaultMatrons = ['Assign Matron/Patron in Boarding/HR'];
  static const List<String> defaultRooms = [
    'Room 1',
    'Room 2',
    'Room 3',
    'Room 4',
    'Room 5',
    'Room 6',
    'Room 7',
    'Room 8',
  ];
  static final List<String> defaultBeds = [
    for (var i = 1; i <= 20; i++) 'Bed $i',
  ];

  static const Map<String, List<String>> regionDistricts = {
    'Pwani': ['Chalinze', 'Bagamoyo', 'Kibaha', 'Kibaha Urban', 'Kisarawe', 'Mafia', 'Mkuranga', 'Rufiji'],
    'Dar es Salaam': ['Ilala', 'Kinondoni', 'Temeke', 'Ubungo', 'Kigamboni'],
    'Arusha': ['Arusha City', 'Arusha Rural', 'Karatu', 'Longido', 'Meru', 'Monduli', 'Ngorongoro'],
    'Dodoma': ['Bahi', 'Chamwino', 'Chemba', 'Dodoma Urban', 'Kondoa', 'Kongwa', 'Mpwapwa'],
    'Geita': ['Bukombe', 'Chato', 'Geita', 'Geita Town', 'Mbogwe', 'Nyanghwale'],
    'Iringa': ['Iringa Rural', 'Iringa Urban', 'Kilolo', 'Mafinga Town', 'Mufindi'],
    'Kagera': ['Biharamulo', 'Bukoba Rural', 'Bukoba Urban', 'Karagwe', 'Kyerwa', 'Missenyi', 'Muleba', 'Ngara'],
    'Katavi': ['Mlele', 'Mpanda', 'Mpanda Town', 'Tanganyika'],
    'Kigoma': ['Buhigwe', 'Kakonko', 'Kasulu', 'Kasulu Town', 'Kibondo', 'Kigoma Rural', 'Kigoma Ujiji', 'Uvinza'],
    'Kilimanjaro': ['Hai', 'Moshi Rural', 'Moshi Urban', 'Mwanga', 'Rombo', 'Same', 'Siha'],
    'Lindi': ['Kilwa', 'Lindi Rural', 'Lindi Urban', 'Liwale', 'Nachingwea', 'Ruangwa'],
    'Manyara': ['Babati Rural', 'Babati Town', 'Hanang', 'Kiteto', 'Mbulu', 'Simanjiro'],
    'Mara': ['Bunda', 'Butiama', 'Musoma Rural', 'Musoma Urban', 'Rorya', 'Serengeti', 'Tarime'],
    'Mbeya': ['Busokelo', 'Chunya', 'Kyela', 'Mbarali', 'Mbeya City', 'Mbeya Rural', 'Rungwe'],
    'Morogoro': ['Gairo', 'Ifakara Town', 'Kilombero', 'Kilosa', 'Malinyi', 'Morogoro Rural', 'Morogoro Urban', 'Mvomero', 'Ulanga'],
    'Mtwara': ['Masasi', 'Masasi Town', 'Mtwara Rural', 'Mtwara Urban', 'Nanyamba', 'Nanyumbu', 'Newala', 'Tandahimba'],
    'Mwanza': ['Ilemela', 'Kwimba', 'Magu', 'Misungwi', 'Nyamagana', 'Sengerema', 'Ukerewe'],
    'Njombe': ['Ludewa', 'Makambako Town', 'Makete', 'Njombe Rural', 'Njombe Town', 'Wangingombe'],
    'Pemba North': ['Micheweni', 'Wete'],
    'Pemba South': ['Chake Chake', 'Mkoani'],
    'Rukwa': ['Kalambo', 'Nkasi', 'Sumbawanga Rural', 'Sumbawanga Urban'],
    'Ruvuma': ['Mbinga', 'Mbinga Town', 'Namtumbo', 'Nyasa', 'Songea Rural', 'Songea Urban', 'Tunduru'],
    'Shinyanga': ['Kahama Town', 'Kahama Rural', 'Kishapu', 'Shinyanga Rural', 'Shinyanga Urban'],
    'Simiyu': ['Bariadi', 'Busega', 'Itilima', 'Maswa', 'Meatu'],
    'Singida': ['Ikungi', 'Iramba', 'Itigi', 'Manyoni', 'Mkalama', 'Singida Rural', 'Singida Urban'],
    'Songwe': ['Ileje', 'Mbozi', 'Momba', 'Songwe', 'Tunduma Town'],
    'Tabora': ['Igunga', 'Kaliua', 'Nzega', 'Nzega Town', 'Sikonge', 'Tabora Urban', 'Urambo', 'Uyui'],
    'Tanga': ['Bumbuli', 'Handeni', 'Handeni Town', 'Kilindi', 'Korogwe', 'Korogwe Town', 'Lushoto', 'Mkinga', 'Muheza', 'Pangani', 'Tanga City'],
    'Zanzibar North': ['Kaskazini A', 'Kaskazini B'],
    'Zanzibar South': ['Kati', 'Kusini'],
    'Zanzibar Urban/West': ['Magharibi A', 'Magharibi B', 'Mjini'],
  };

  static const Map<String, List<String>> districtWards = {
    'Chalinze': [
      'Bwilingu',
      'Chalinze',
      'Chalinze Mzee',
      'Kibindu',
      'Kimange',
      'Kiwangwa',
      'Lugoba',
      'Mandera',
      'Mboga',
      'Miono',
      'Mkange',
      'Msata',
      'Msoga',
      'Pera',
      'Talawanda',
      'Ubenazomozi',
      'Vigwaza',
    ],
    'Bagamoyo': ['Dunda', 'Fukayosi', 'Kerege', 'Kiromo', 'Kisutu', 'Magomeni', 'Makurunge', 'Nianjema', 'Yombo', 'Zinga'],
    'Kibaha': ['Bokomnemela', 'Dutumi', 'Gwata', 'Janga', 'Kawawa', 'Kikongo', 'Kilangalanga', 'Kwakoa', 'Magindu', 'Mlandizi', 'Ruvu', 'Soga'],
    'Kibaha Urban': ['Kibaha', 'Kongowe', 'Maili Moja', 'Msangani', 'Mkuza', 'Pangani', 'Picha ya Ndege', 'Sofu', 'Tangini', 'Tumbi', 'Visiga'],
    'Kisarawe': ['Chole', 'Kibuta', 'Kiluvya', 'Kisarawe', 'Kurui', 'Mafizi', 'Maneromango', 'Marui', 'Marumbo', 'Masaki', 'Msanga', 'Msimbu', 'Mzenga', 'Vihingo', 'Vikumburu'],
    'Mkuranga': ['Bupu', 'Dondwe', 'Kiparanganda', 'Kisiju', 'Kitomondo', 'Lukanga', 'Magawa', 'Mbezi', 'Mkamba', 'Mkuranga', 'Msonga', 'Mwandege', 'Nyamato', 'Panzuo', 'Shungubweni', 'Tambani', 'Vikindu'],
    'Rufiji': ['Chumbi', 'Ikwiriri', 'Kipugira', 'Mbwara', 'Mgomba', 'Mkongo', 'Mohoro', 'Mwaseni', 'Ngorongo', 'Umwe', 'Utete'],
    'Mafia': ['Baleni', 'Jibondo', 'Kanga', 'Kiegeani', 'Kilindoni', 'Kirongwe', 'Mibulani', 'Ndagoni'],
    'Kinondoni': ['Bunju', 'Hananasif', 'Kawe', 'Kigogo', 'Kijitonyama', 'Kinondoni', 'Kunduchi', 'Mabwepande', 'Magomeni', 'Makongo', 'Makumbusho', 'Mbezi Juu', 'Mbweni', 'Mikocheni', 'Msasani', 'Mwananyamala', 'Mzimuni', 'Ndugumbi', 'Tandale', 'Wazo'],
    'Ilala': ['Buguruni', 'Chanika', 'Gerezani', 'Gongolamboto', 'Ilala', 'Jangwani', 'Kariakoo', 'Kinyerezi', 'Kipawa', 'Kitunda', 'Kisutu', 'Kivukoni', 'Kivule', 'Kiwalani', 'Mchafukoge', 'Mchikichini', 'Msongola', 'Pugu', 'Segerea', 'Tabata', 'Ukonga', 'Upanga', 'Vingunguti'],
    'Ubungo': ['Goba', 'Kibamba', 'Kimara', 'Kwembe', 'Mabibo', 'Makuburi', 'Makurumla', 'Manzese', 'Mbezi', 'Mburahati', 'Msigani', 'Saranga', 'Sinza', 'Ubungo'],
    'Temeke': ['Azimio', 'Buza', 'Chamazi', 'Changombe', 'Charambe', 'Keko', 'Kiburugwa', 'Kilakala', 'Kurasini', 'Makangarawe', 'Mbagala', 'Mbagala Kuu', 'Mianzini', 'Miburani', 'Mtoni', 'Sandali', 'Tandika', 'Temeke', 'Toangoma', 'Yombo Vituka'],
    'Kigamboni': ['Kibada', 'Kigamboni', 'Kimbiji', 'Kisarawe II', 'Mjimwema', 'Pembamnazi', 'Somangila', 'Tungi', 'Vijibweni'],
    'Arusha City': ['Baraa', 'Daraja Mbili', 'Elerai', 'Engutoto', 'Kaloleni', 'Kati', 'Kimandolu', 'Lemara', 'Levolosi', 'Moshono', 'Muriet', 'Ngarenaro', 'Olasiti', 'Olmoti', 'Oloirien', 'Sekei', 'Sinoni', 'Sokon I', 'Terrat', 'Themi', 'Unga Ltd'],
    'Arusha Rural': ['Akheri', 'Bangata', 'Bwawani', 'Ilkidinga', 'Kikwe', 'Kimnyak', 'Kiutu', 'Laroi', 'Mateves', 'Mlangarini', 'Moivo', 'Mussa', 'Nduruma', 'Oldonyosambu', 'Oljoro', 'Olturoto', 'Oltrumet', 'Sambasha', 'Tarakwa'],
    'Meru': ['Akheri', 'Kikatiti', 'Kikwe', 'Kingori', 'Leguruki', 'Majengo', 'Maji ya Chai', 'Makiba', 'Maroroni', 'Mbuguni', 'Ndatu', 'Ngarenanyuki', 'Nkoanrua', 'Nkoaranga', 'Nkoarisambu', 'Poli', 'Seela Singisi', 'Songoro', 'Usa River'],
    'Dodoma Urban': ['Chahwa', 'Chamwino', 'Changombe', 'Chihanga', 'Dodoma Makulu', 'Hazina', 'Hombolo', 'Ihumwa', 'Ipagala', 'Iyumbu', 'Kikombo', 'Kikuyu Kaskazini', 'Kikuyu Kusini', 'Kilimani', 'Kiwanja cha Ndege', 'Kizota', 'Madukani', 'Majengo', 'Makole', 'Makutupora', 'Matumbulu', 'Mbabala', 'Mbalawala', 'Miyuji', 'Mkonze', 'Mnadani', 'Mpunguzi', 'Msalato', 'Mtumba', 'Nala', 'Ngongonha', 'Nkuhungu', 'Ntyuka', 'Nzuguni', 'Tambukareli', 'Uhuru', 'Viwandani', 'Zuzu'],
    'Geita Town': ['Buhalahala', 'Bungwe', 'Bulela', 'Ihanamilo', 'Kalangalala', 'Kasamwa', 'Kanyala', 'Mgusu', 'Mtakuja', 'Nyankumbu', 'Nyanghwale', 'Shiloleli'],
    'Iringa Urban': ['Gangilonga', 'Igumbilo', 'Ilala', 'Isakalilo', 'Kihesa', 'Kitanzini', 'Kitwiru', 'Kwakilosa', 'Makorongoni', 'Mivinjeni', 'Mkwawa', 'Mlandege', 'Mshindo', 'Mtwivila', 'Mwangata', 'Nduli', 'Ruaha'],
    'Bukoba Urban': ['Bakoba', 'Bilele', 'Buhembe', 'Hamugembe', 'Ijuganyondo', 'Kagondo', 'Kahororo', 'Kashai', 'Kibeta', 'Kitendaguro', 'Miembeni', 'Nshambya', 'Nyanga', 'Rwamishenye'],
    'Mpanda Town': ['Ilembo', 'Kashaulili', 'Kawajense', 'Kazima', 'Makanyagio', 'Misunkumilo', 'Mpanda Hotel', 'Mwamkulu', 'Nsemulwa', 'Shanwe', 'Uwanja wa Ndege'],
    'Kigoma Ujiji': ['Bangwe', 'Buhanda', 'Businde', 'Buzebazeba', 'Gungu', 'Kagera', 'Kasimbu', 'Kasingirima', 'Katonga', 'Kibirizi', 'Kigoma', 'Kitongoni', 'Machinjioni', 'Majengo', 'Mwanga Kaskazini', 'Mwanga Kusini', 'Rubuga', 'Rusimbi'],
    'Moshi Urban': ['Bondeni', 'Kaloleni', 'Karanga', 'Kiboriloni', 'Kilimanjaro', 'Kiusa', 'Korongoni', 'Longuo B', 'Majengo', 'Mawenzi', 'Miembeni', 'Mfumuni', 'Mji Mpya', 'Msaranga', 'Ngambo', 'Njoro', 'Pasua', 'Rau', 'Shirimatunda', 'Soweto'],
    'Hai': ['Bomangombe', 'Bondeni', 'Kia', 'Machame Kaskazini', 'Machame Magharibi', 'Machame Mashariki', 'Machame Narumu', 'Machame Uroki', 'Masama Kusini', 'Masama Magharibi', 'Masama Mashariki', 'Masama Rundugai', 'Mnadani', 'Muungano', 'Romu'],
    'Lindi Urban': ['Chikonji', 'Jamhuri', 'Makonde', 'Matopeni', 'Mbanja', 'Mikumbi', 'Mingoyo', 'Mitandi', 'Msinjahili', 'Mtanda', 'Mwenge', 'Nachingwea', 'Ndoro', 'Ngapa', 'Rahaleo', 'Rasbura', 'Tandangongoro', 'Wailes'],
    'Babati Town': ['Bagara', 'Babati', 'Bonga', 'Maisaka', 'Mutuka', 'Nangara', 'Sigino', 'Singe'],
    'Musoma Urban': ['Bweri', 'Buhare', 'Iringo', 'Kamunyonge', 'Kigera', 'Kitaji', 'Makoko', 'Mukendo', 'Mwigobero', 'Mwisenge', 'Nyakato', 'Nyamatare', 'Nyasho'],
    'Mbeya City': ['Forest', 'Ghana', 'Iduda', 'Iganjo', 'Iganzo', 'Igawilo', 'Ilomba', 'Isanga', 'Isyesye', 'Itagano', 'Itende', 'Itezi', 'Itiji', 'Iwambi', 'Iyela', 'Iyunga', 'Iziwa', 'Kalobe', 'Maendeleo', 'Maanga', 'Majengo', 'Mabatini', 'Mbalizi Road', 'Mwakibete', 'Mwansekwa', 'Mwasanga', 'Nonde', 'Nsalaga', 'Nsoho', 'Nzovwe', 'Ruanda', 'Sinde', 'Sisimba', 'Tembela', 'Uyole'],
    'Morogoro Urban': ['Boma', 'Bigwa', 'Chamwino', 'Kichangani', 'Kihonda', 'Kihonda Maghorofani', 'Kilakala', 'Kingo', 'Kingolwira', 'Kiwanja cha Ndege', 'Luhungo', 'Lukobe', 'Mafiga', 'Mafisa', 'Magadu', 'Mazimbu', 'Mbuyuni', 'Mindu', 'Mji Mkuu', 'Mji Mpya', 'Mkundi', 'Mlimani', 'Mwembesongo', 'Mzinga', 'Sabasaba', 'Sultan Area', 'Tungi', 'Uwanja wa Taifa'],
    'Kilosa': ['Berega', 'Chanzuru', 'Dumila', 'Kasiki', 'Kidete', 'Kidodi', 'Kilangali', 'Kimamba A', 'Kimamba B', 'Kisanga', 'Kitete', 'Lumbiji', 'Mabwerebwere', 'Madoto', 'Magole', 'Magomeni', 'Magubike', 'Malolo', 'Mamboya', 'Masanzu', 'Mikumi', 'Mkwatani', 'Msowero', 'Mteki', 'Mtumbatu', 'Rudewa', 'Ruaha', 'Ulaya', 'Zombo'],
    'Mtwara Urban': ['Chikongola', 'Chuno', 'Jangwani', 'Kisungule', 'Likombe', 'Magengeni', 'Majengo', 'Mitengo', 'Mtonya', 'Naliendele', 'Rahaleo', 'Reli', 'Shangani', 'Ufukoni', 'Vigaeni'],
    'Nyamagana': ['Buhongwa', 'Butimba', 'Igogo', 'Igoma', 'Isamilo', 'Kishili', 'Luchelele', 'Lwanhima', 'Mabatini', 'Mahina', 'Mbugani', 'Mhandu', 'Mirongo', 'Mkuyuni', 'Mkolani', 'Nyakato', 'Nyamagana', 'Pamba'],
    'Ilemela': ['Bugogwa', 'Buswelu', 'Buzuruga', 'Ibungilo', 'Ilemela', 'Kahama', 'Kawekamo', 'Kirumba', 'Kiseke', 'Kitangiri', 'Mecco', 'Nyakato', 'Nyamhongolo', 'Nyamanoro', 'Pasiansi', 'Sangabuye', 'Shibula'],
    'Njombe Town': ['Iwungilo', 'Kifanya', 'Lugenge', 'Luponde', 'Makowo', 'Matola', 'Mjimwema', 'Njombe Mjini', 'Ramadhani', 'Utalingolo', 'Uwemba', 'Yakobi'],
    'Micheweni': ['Chamboni', 'Chimoni', 'Chwaka', 'Kinowe', 'Konde', 'Majenzi', 'Makongeni', 'Mgogoni', 'Micheweni', 'Msuka Magharibi', 'Msuka Mashariki', 'Shumba Mjini', 'Shumba Viamboni', 'Size', 'Tumbe Magharibi', 'Tumbe Mashariki', 'Wingwi Mapofu', 'Wingwi Njuguni'],
    'Wete': ['Bopwe', 'Chanjamjawiri', 'Fundo', 'Gando', 'Jadida', 'Junguni', 'Kambini', 'Kinyasini', 'Kisiwani', 'Kiungoni', 'Kojani', 'Limbani', 'Maziwani', 'Mtambwe Kaskazini', 'Mtambwe Kusini', 'Mzambarauni Takao', 'Pandani', 'Selem', 'Ukunjwi', 'Utaani'],
    'Chake Chake': ['Chachani', 'Chanjaani', 'Chonga', 'Gombani', 'Kibokoni', 'Kichungwani', 'Kilindi', 'Kwale', 'Madungu', 'Matale', 'Mbuzini', 'Mfikiwa', 'Mgogoni', 'Michungwani', 'Mkoroshoni', 'Msingini', 'Mvumoni', 'Ndagoni', 'Ngambwa', 'Ole', 'Pujini', 'Shungi', 'Tibirinzi', 'Uwandani', 'Vitongoji', 'Wara', 'Wawi', 'Wesha', 'Ziwani'],
    'Mkoani': ['Chambani', 'Changaweni', 'Chokocho', 'Chole', 'Chumbageni', 'Jombwe', 'Kangani', 'Kendwa', 'Kengeja', 'Kisiwa Panza', 'Kuuku', 'Makombeni', 'Makoongwe', 'Mbuguani', 'Michenzani', 'Minazini', 'Mizingani', 'Mkoani', 'Mkanyageni', 'Mtambile', 'Mtakata', 'Mwambe', 'Ngombeni', 'Shamiani', 'Stahabu', 'Ukutini', 'Uweleni', 'Wambaa'],
    'Sumbawanga Urban': ['Chanji', 'Izia', 'Kasense', 'Katandala', 'Kizwite', 'Lwiche', 'Mafulala', 'Malangali', 'Matanga', 'Mazwi', 'Milanzi', 'Mollo', 'Msua', 'Ntendo', 'Pito', 'Senga', 'Sumbawanga'],
    'Songea Urban': ['Bombambili', 'Lizaboni', 'Majengo', 'Matarawe', 'Matogoro', 'Mfaranyaki', 'Misufini', 'Mletele', 'Msamala', 'Mshangano', 'Mwengemshindo', 'Ndilimalitembo', 'Ruhuwiko', 'Ruvuma', 'Seed Farm', 'Subira', 'Tanga'],
    'Shinyanga Urban': ['Chamaguha', 'Chibe', 'Ibinzamata', 'Ibadakuli', 'Kambarage', 'Kitangili', 'Kizumbi', 'Kolandoto', 'Lubaga', 'Masekelo', 'Mjini', 'Mwamalili', 'Mwawaza', 'Ndala', 'Ndembezi', 'Ngokolo', 'Old Shinyanga'],
    'Kahama Town': ['Busoka', 'Ihungo', 'Kagongwa', 'Kahama Mjini', 'Kilago', 'Kinaga', 'Majengo', 'Malunga', 'Mhongolo', 'Mondo', 'Mwendakulima', 'Nyahanga', 'Nyandekwa', 'Nyasubi', 'Nyihogo', 'Wendele', 'Zongomera'],
    'Bariadi': ['Bariadi', 'Bunamhala', 'Dutwa', 'Gilya', 'Guduwi', 'Ikungulyabashashi', 'Isanga', 'Kasoli', 'Kilalo', 'Malambo', 'Mhango', 'Mwaubingi', 'Mwaumatondo', 'Nkololo', 'Nyangokolwa', 'Sakwe', 'Sapiwi', 'Somanda'],
    'Singida Urban': ['Ipembe', 'Kindai', 'Kisaki', 'Majengo', 'Mandewa', 'Mingaa', 'Misuna', 'Mitunduruni', 'Mtamaa', 'Mtipa', 'Mughanga', 'Mungumaji', 'Mwankoko', 'Uhamaka', 'Unambwe', 'Unyambwa', 'Unyamikumbi', 'Utemini'],
    'Tunduma Town': ['Chapwa', 'Chipaka', 'Chiwanda', 'Kaloleni', 'Katete', 'Majengo', 'Makambini', 'Maporomoko', 'Mpemba', 'Muungano', 'Mwaka', 'Sogea', 'Tunduma', 'Uwanjani'],
    'Tabora Urban': ['Chemchem', 'Cheyo', 'Gongoni', 'Ifucha', 'Isevya', 'Itetemia', 'Itonjanda', 'Kabila', 'Kakola', 'Kalunde', 'Kanyenye', 'Kiloleni', 'Kitete', 'Malolo', 'Mapambano', 'Mbugani', 'Mgombelwa', 'Mihogoni', 'Mtendeni', 'Mwinyi', 'Ndevelwa', 'Ngambo', 'Tambukareli', 'Tumbi', 'Uyui'],
    'Tanga City': ['Central', 'Chongoleani', 'Chumbageni', 'Duga', 'Kange', 'Kiomoni', 'Kirare', 'Mabawa', 'Mabokweni', 'Magomeni', 'Majengo', 'Makorora', 'Marungu', 'Maweni', 'Mnyanjani', 'Msambweni', 'Mwanzange', 'Mzizima', 'Ngamiani Kaskazini', 'Ngamiani Kati', 'Ngamiani Kusini', 'Nguvumali', 'Pongwe', 'Tangasisi', 'Tongoni', 'Usagara'],
    'Korogwe Town': ['Bagamoyo', 'Kilole', 'Kwamndolwa', 'Kwamsisi', 'Magunga', 'Majengo', 'Manundu', 'Mtonga', 'Ngombezi', 'Old Korogwe'],
    'Handeni Town': ['Chanika', 'Kideleko', 'Konje', 'Kwamagome', 'Kwediyamba', 'Kwenjugo', 'Malezi', 'Mdoe', 'Mlimani', 'Msasa', 'Ndorwe', 'Vibaoni'],
    'Kaskazini A': ['Banda Kuu', 'Bandamaji', 'Chaani Kubwa', 'Chaani Masingini', 'Chutama', 'Fukuchani', 'Gamba', 'Gomani', 'Kandwi', 'Kibeni', 'Kidombo', 'Kidoti', 'Kigomani', 'Kigongoni', 'Kigunda', 'Kijini', 'Kikobweni', 'Kilimani', 'Kilindi', 'Kinyasini', 'Kivunge', 'Matemwe', 'Mkwajuni', 'Moga', 'Mto wa Pwani', 'Muwange', 'Nungwi', 'Pitanazako', 'Potoa', 'Pwani Mchangani', 'Tazari', 'Tumbatu'],
    'Kaskazini B': ['Bumbwini Misufini', 'Donge Karange', 'Donge Kipange', 'Donge Mbiji', 'Donge Mtambile', 'Donge Vijibweni', 'Fujoni', 'Kiongwe Kidogo', 'Kisongoni', 'Kitope', 'Kiwengwa', 'Mafufuni', 'Mahonda', 'Makoba', 'Mangapwani', 'Matetema', 'Mbaleni', 'Mgambo', 'Misufini', 'Mkadini', 'Mkataleni', 'Mnyimbi', 'Pangeni', 'Upenja', 'Zingwezingwe'],
    'Kati': ['Bambi', 'Binguni', 'Bungi', 'Charawe', 'Cheju', 'Chwaka', 'Dunga Bweni', 'Dunga Kiembeni', 'Ghana', 'Jendele', 'Jumbi', 'Kiboje Mkwajuni', 'Kiboje Mwembeshauri', 'Kidimni', 'Kijibwemtu', 'Kikungwi', 'Koani', 'Machui', 'Marumbi', 'Mchangani', 'Mgeni Haji', 'Mitakawani', 'Mpapa', 'Ndijani', 'Ngambwa', 'Pagali', 'Pongwe', 'Tunduni', 'Tunguu', 'Ubago', 'Ukongoroni', 'Uroa', 'Uzini'],
    'Kusini': ['Bwejuu', 'Dongwe', 'Jambiani Kikadini', 'Jambiani Kibigija', 'Kajengwa', 'Kibigija', 'Kikadini', 'Kitogani', 'Kizimkazi Dimbani', 'Kizimkazi Mkunguni', 'Makunduchi', 'Michamvi', 'Mtende', 'Muyuni', 'Muungoni', 'Mzuri', 'Nganani', 'Paje', 'Tasani'],
    'Magharibi A': ['Bububu', 'Bumbwisudi', 'Chuini', 'Dole', 'Fuoni Kijitoupele', 'Kama', 'Kibweni', 'Kihinani', 'Kianga', 'Kizimbani', 'Mbuzini', 'Mfenesini', 'Mtoni', 'Mtoni Kidatu', 'Mwanyanya', 'Mwakaje', 'Mwera', 'Sharifumsa', 'Welezo'],
    'Magharibi B': ['Bweleo', 'Chukwani', 'Dimani', 'Fuoni Kibondeni', 'Fumba', 'Kiembesamaki', 'Kijitoupele', 'Kinuni', 'Kombeni', 'Magogoni', 'Mbweni', 'Melinne', 'Mombasa', 'Mwanakwerekwe', 'Pangawe', 'Shakani', 'Sokoni', 'Tomondo'],
    'Mjini': ['Amani', 'Chumbuni', 'Gulioni', 'Jangombe', 'Karakana', 'Kikwajuni Juu', 'Kilimani', 'Kiponda', 'Kisimamajongoo', 'Kwahani', 'Kwamtipura', 'Magomeni', 'Makadara', 'Malindi', 'Matarumbeta', 'Mchangani', 'Miembeni', 'Mikunguni', 'Mkele', 'Mkunazini', 'Mlandege', 'Mpendae', 'Muembetanga', 'Nyerere', 'Rahaleo', 'Sebleni', 'Shangani', 'Shaurimoyo', 'Sogea', 'Vikokotoni'],
  };

  static const Map<String, List<String>> chalinzeWardVillages = {
    'Bwilingu': ['Bwilingu Mjini', 'Chalinze Junction', 'Kikwete Street', 'Miembe Saba', 'Pera Kwa Mhina', 'Stendi Mpya'],
    'Chalinze': ['Chalinze Kati', 'Majengo', 'Sokoni', 'Stendi Mpya', 'Mbuyuni'],
    'Chalinze Mzee': ['Chalinze Mzee', 'Kwa Mrope', 'Msufini', 'Mlandizi Rd'],
    'Kibindu': ['Kibindu', 'Kwamduma', 'Kwa Mngumi', 'Kwamsanja'],
    'Kimange': ['Kimange', 'Kihangaiko', 'Kwa Matimbwa', 'Mbwewe Rd'],
    'Kiwangwa': ['Kiwangwa', 'Bago', 'Masugulu', 'Msinune'],
    'Lugoba': ['Lugoba', 'Makombe', 'Mindutulieni', 'Saleni'],
    'Mandera': ['Mandera', 'Kibaoni', 'Mdaula Ndogo', 'Rupungwi'],
    'Mboga': ['Mboga', 'Chahua', 'Mdaula', 'Tonga'],
    'Miono': ['Miono', 'Kikaro', 'Kweikonje', 'Mandamazingara'],
    'Mkange': ['Mkange', 'Matipwili', 'Mkwaja Rd', 'Saadani'],
    'Msata': ['Msata', 'Kihangaiko', 'Mazizi', 'Mkoko', 'Pongwe Msungura'],
    'Msoga': ['Msoga', 'Diozile', 'Lunga', 'Mindukene', 'Tonga'],
    'Pera': ['Pera', 'Kiboga', 'Msimbani', 'Pongwe Kiona'],
    'Talawanda': ['Talawanda', 'Kisanga', 'Kwa Mkonge', 'Msigi'],
    'Ubenazomozi': ['Ubenazomozi', 'Kaloleni', 'Magindu', 'Mwidu'],
    'Vigwaza': ['Vigwaza', 'Buyuni', 'Kikaro', 'Milo', 'Ruvu Darajani'],
  };
}
