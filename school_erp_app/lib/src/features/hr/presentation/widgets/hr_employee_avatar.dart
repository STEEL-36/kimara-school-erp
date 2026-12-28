import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';

/// Employee avatar — passport photo when uploaded, initials otherwise.
class HrEmployeeAvatar extends ConsumerWidget {
  const HrEmployeeAvatar({
    super.key,
    required this.fullName,
    this.passportPhotoDocumentId,
    this.radius = 24,
  });

  final String fullName;
  final String? passportPhotoDocumentId;
  final double radius;

  String get _initials =>
      fullName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').where((e) => e.isNotEmpty).take(2).join().toUpperCase();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final docId = passportPhotoDocumentId;
    if (docId == null || docId.isEmpty) {
      return _initialsAvatar(context, scheme);
    }

    final async = ref.watch(hrDocumentBytesProvider(docId));
    return async.when(
      loading: () => CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        child: SizedBox(
          width: radius,
          height: radius,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => _initialsAvatar(context, scheme),
      data: (bytes) {
        if (bytes == null || bytes.isEmpty) return _initialsAvatar(context, scheme);
        return CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          backgroundImage: MemoryImage(bytes),
        );
      },
    );
  }

  Widget _initialsAvatar(BuildContext context, ColorScheme scheme) {
    final label = _initials.isNotEmpty ? _initials : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
