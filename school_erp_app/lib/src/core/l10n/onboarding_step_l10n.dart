import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedOnboardingStepTitle(AppLocalizations l10n, String id) => switch (id) {
      'profile' => l10n.onbStepProfileTitle,
      'branding' => l10n.onbStepBrandingTitle,
      'academic_year' => l10n.onbStepAcademicYearTitle,
      'classes' => l10n.onbStepClassesTitle,
      'staff' => l10n.onbStepStaffTitle,
      'parents' => l10n.onbStepParentsTitle,
      'students' => l10n.onbStepStudentsTitle,
      'fees' => l10n.onbStepFeesTitle,
      'verification' => l10n.onbStepVerificationTitle,
      'go_live' => l10n.onbStepGoLiveTitle,
      _ => id,
    };

String localizedOnboardingStepDescription(AppLocalizations l10n, String id) => switch (id) {
      'profile' => l10n.onbStepProfileDesc,
      'branding' => l10n.onbStepBrandingDesc,
      'academic_year' => l10n.onbStepAcademicYearDesc,
      'classes' => l10n.onbStepClassesDesc,
      'staff' => l10n.onbStepStaffDesc,
      'parents' => l10n.onbStepParentsDesc,
      'students' => l10n.onbStepStudentsDesc,
      'fees' => l10n.onbStepFeesDesc,
      'verification' => l10n.onbStepVerificationDesc,
      'go_live' => l10n.onbStepGoLiveDesc,
      _ => '',
    };
