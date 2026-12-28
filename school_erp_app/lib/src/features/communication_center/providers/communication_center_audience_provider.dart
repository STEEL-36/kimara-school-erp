import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';

final communicationAudienceOptionsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(communicationCenterRepositoryProvider).audienceOptions();
});
