import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class StudentRepository {
  const StudentRepository(this._dio);
  final Dio _dio;

  Future<List<Student>> listStudents({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/students',
      options: Options(),
    );
    final raw = (response.data?['items'] as List<dynamic>? ?? []);
    return raw.map((item) {
      final json = item as Map<String, dynamic>;
      return Student(
        id: json['id'] as String? ?? '',
        admissionNo: json['admissionNo'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        studentType: json['studentType'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        studentStatus: json['studentStatus'] as String? ?? 'PENDING_APPROVAL',
        academicApprovalStatus: json['academicApprovalStatus'] as String? ?? 'PENDING',
        passportPhotoDocumentId: json['passportPhotoDocumentId'] as String?,
      );
    }).toList();
  }

  Future<Map<String, dynamic>> createStudent({
    required StudentRegistration registration,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students',
      data: registration.toJson(),
      options: Options(),
    );
    return response.data ?? {};
  }

  Future<StudentDetail> getStudent({required String id, required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/students/$id',
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentRegistration> getStudentRegistration({
    required String id,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/students/$id',
      options: Options(),
    );
    return StudentRegistration.fromJson(response.data ?? {});
  }

  Future<StudentRegistration> updateStudent({
    required String id,
    required StudentRegistration registration,
    required String roleHeader,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/v1/students/$id',
      data: registration.toJson(),
      options: Options(),
    );
    return StudentRegistration.fromJson(response.data ?? {});
  }

  Future<List<StudentDetail>> listPendingAssignments({
    required StudentAssignmentArea area,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/students/pending-assignments',
      queryParameters: {'area': area.apiValue},
      options: Options(),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => StudentDetail.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<StudentDetail> assignAcademic({
    required String studentId,
    required String className,
    required String streamName,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/academic',
      data: {'className': className, 'streamName': streamName},
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> assignTransport({
    required String studentId,
    required String route,
    required String vehicle,
    required String driver,
    String? pickupPoint,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/transport',
      data: {
        'route': route,
        'vehicle': vehicle,
        'driver': driver,
        if (pickupPoint != null) 'pickupPoint': pickupPoint,
      },
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> assignBoardingDormitory({
    required String studentId,
    required String dormitory,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/boarding-dormitory',
      data: {'dormitory': dormitory},
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> assignBoardingBed({
    required String studentId,
    required String room,
    required String bed,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/boarding-bed',
      data: {'room': room, 'bed': bed},
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> assignFinance({
    required String studentId,
    required List<Map<String, dynamic>> feeCharges,
    required String roleHeader,
    String? bankControlNumber,
  }) async {
    final trimmedCtrl = bankControlNumber?.trim();
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/finance',
      data: {
        'feeCharges': feeCharges,
        if (trimmedCtrl != null && trimmedCtrl.isNotEmpty) 'bankControlNumber': trimmedCtrl,
      },
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> assignBoarding({
    required String studentId,
    required String dormitory,
    required String room,
    required String bed,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/assignments/boarding',
      data: {'dormitory': dormitory, 'room': room, 'bed': bed},
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<StudentDetail> transferStudent({
    required String studentId,
    required String className,
    required String streamName,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/$studentId/transfer',
      data: {'className': className, 'streamName': streamName},
      options: Options(),
    );
    return StudentDetail.fromJson(response.data ?? {});
  }

  Future<List<StudentDetail>> bulkAssignAcademic({
    required List<Map<String, dynamic>> assignments,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/bulk-assign/academic',
      data: {'assignments': assignments},
      options: Options(),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => StudentDetail.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<int>> downloadBatchRegistrationTemplate({required String roleHeader}) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/students/batch-register/template',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          'x-role': roleHeader,
          'Accept': '*/*',
        },
      ),
    );
    return response.data ?? [];
  }

  Future<Map<String, dynamic>> uploadBatchRegistration({
    required String fileBase64,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/students/batch-register',
      data: {'fileBase64': fileBase64},
      options: Options(),
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> uploadDocument(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/students/documents', data: body);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> getDocument(String documentId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/students/documents/$documentId');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> exportAdmissionConfirmation({
    required String studentId,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/students/$studentId/admission-confirmation',
      options: Options(),
    );
    return response.data ?? {};
  }
}

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepository(ref.watch(dioProvider)),
);
