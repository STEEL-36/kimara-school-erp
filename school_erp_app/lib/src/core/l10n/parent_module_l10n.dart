import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedParentModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'leave' => l10n.parentModLeaveTitle,
      'profile' => l10n.parentModProfileTitle,
      'attendance' => l10n.navAttendance,
      'timetable' => l10n.parentModTimetableTitle,
      'results' => l10n.parentModResultsTitle,
      'fees' => l10n.parentModFeesTitle,
      'health' => l10n.navHealth,
      'discipline' => l10n.navDiscipline,
      'transport' => l10n.navTransport,
      'announcements' => l10n.parentModAnnouncementsTitle,
      'messages' => l10n.parentModMessagesTitle,
      'events' => l10n.parentModEventsTitle,
      'contact' => l10n.parentModContactTitle,
      _ => id,
    };

String localizedParentModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'leave' => l10n.parentModLeaveSubtitle,
      'profile' => l10n.parentModProfileSubtitle,
      'attendance' => l10n.parentModAttendanceSubtitle,
      'timetable' => l10n.parentModTimetableSubtitle,
      'results' => l10n.parentModResultsSubtitle,
      'fees' => l10n.parentModFeesSubtitle,
      'health' => l10n.parentModHealthSubtitle,
      'discipline' => l10n.parentModDisciplineSubtitle,
      'transport' => l10n.parentModTransportSubtitle,
      'announcements' => l10n.parentModAnnouncementsSubtitle,
      'messages' => l10n.parentModMessagesSubtitle,
      'events' => l10n.parentModEventsSubtitle,
      'contact' => l10n.parentModContactSubtitle,
      _ => '',
    };

String localizedParentGuardianLabel(AppLocalizations l10n, String type) => switch (type) {
      'FATHER' => l10n.parentGuardianFather,
      'MOTHER' => l10n.parentGuardianMother,
      'SPONSOR' => l10n.parentGuardianSponsor,
      'RELATIVE' => l10n.parentGuardianRelative,
      _ => l10n.parentGuardianDefault,
    };
