import 'package:school_erp_server/src/workflows/workflow_stage.dart';

enum WorkflowType {
  boarding,
  medical,
  dayScholar,
  leaveBoarding,
  leaveBoardingMedical,
  leaveDayScholar,
  leaveDayScholarMedical,
  staffLeave,
}

class WorkflowEngine {
  List<WorkflowStage> stagesForType(WorkflowType type, {List<WorkflowStage>? override}) {
    if (override != null && override.isNotEmpty) return override;
    switch (type) {
      case WorkflowType.boarding:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.boardingGuardianReview,
          WorkflowStage.administrationApproval,
          WorkflowStage.securityClearance,
          WorkflowStage.completed,
        ];
      case WorkflowType.medical:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.teacherReview,
          WorkflowStage.healthReview,
          WorkflowStage.administrationApproval,
          WorkflowStage.securityClearance,
          WorkflowStage.completed,
        ];
      case WorkflowType.dayScholar:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.teacherReview,
          WorkflowStage.administrationApproval,
          WorkflowStage.completed,
        ];
      case WorkflowType.leaveBoarding:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.academicMasterReview,
          WorkflowStage.boardingGuardianReview,
          WorkflowStage.headmasterApproval,
          WorkflowStage.securityClearance,
          WorkflowStage.completed,
        ];
      case WorkflowType.leaveBoardingMedical:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.healthReview,
          WorkflowStage.boardingGuardianReview,
          WorkflowStage.headmasterApproval,
          WorkflowStage.securityClearance,
          WorkflowStage.completed,
        ];
      case WorkflowType.leaveDayScholar:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.academicMasterReview,
          WorkflowStage.headmasterApproval,
          WorkflowStage.completed,
        ];
      case WorkflowType.leaveDayScholarMedical:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.healthReview,
          WorkflowStage.headmasterApproval,
          WorkflowStage.completed,
        ];
      case WorkflowType.staffLeave:
        return [
          WorkflowStage.parentRequest,
          WorkflowStage.classTeacherReview,
          WorkflowStage.headmasterApproval,
          WorkflowStage.completed,
        ];
    }
  }

  static WorkflowType leaveWorkflowType({
    required bool isBoarding,
    required bool isMedical,
  }) {
    if (isBoarding) return isMedical ? WorkflowType.leaveBoardingMedical : WorkflowType.leaveBoarding;
    return isMedical ? WorkflowType.leaveDayScholarMedical : WorkflowType.leaveDayScholar;
  }

  static bool isMedicalReason(String reason) {
    const medical = {'MEDICAL', 'MEDICAL_APPOINTMENT', 'HOSPITAL_TREATMENT'};
    return medical.contains(reason.toUpperCase());
  }

  static List<WorkflowStage> stagesFromCodes(List<String> codes) {
    return codes.map(_stageFromCode).whereType<WorkflowStage>().toList();
  }

  static WorkflowStage? _stageFromCode(String raw) {
    final normalized = raw.trim();
    for (final stage in WorkflowStage.values) {
      if (stage.name == normalized) return stage;
    }
    return null;
  }
}
