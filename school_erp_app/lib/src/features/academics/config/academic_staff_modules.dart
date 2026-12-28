import 'package:flutter/material.dart';
import 'package:school_erp_app/src/features/academics/config/academic_master_modules.dart';

/// Head of Department (academic staff) workspace — marks approval only.
abstract final class AcademicStaffModules {
  static const hodMarks = AcademicMasterModule(
    id: 'hod-marks',
    title: 'HOD marks approval',
    subtitle: 'Review teacher submissions before Academic Master',
    icon: Icons.fact_check_outlined,
    route: '/academics/marks',
    functions: ['Pending HOD queue', 'Approve / reject / return', 'Filter by class & subject'],
  );

  static const nectaResults = AcademicMasterModule(
    id: 'necta-results',
    title: 'NECTA results',
    subtitle: 'Official national exam results & analytics',
    icon: Icons.verified_outlined,
    route: '/necta-results',
    functions: ['PSLE / SFNA / FTNA / CSEE / ACSEE', 'View divisions & subject performance'],
  );

  static const all = [hodMarks, nectaResults];
}
