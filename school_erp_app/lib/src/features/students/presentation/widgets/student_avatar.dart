import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Student identity avatar — passport photo when uploaded, initials otherwise.
class StudentAvatar extends ConsumerWidget {
  const StudentAvatar({
    super.key,
    required this.fullName,
    this.photoFileName,
    this.passportPhotoDocumentId,
    this.radius = 36,
  });

  final String fullName;
  final String? photoFileName;
  final String? passportPhotoDocumentId;
  final double radius;

  String get _initials =>
      fullName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').where((e) => e.isNotEmpty).take(2).join().toUpperCase();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final docId = passportPhotoDocumentId;
    if (docId != null && docId.isNotEmpty) {
      final async = ref.watch(studentDocumentBytesProvider(docId));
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

    final hasPhoto = photoFileName != null &&
        photoFileName!.isNotEmpty &&
        (photoFileName!.startsWith('http') || photoFileName!.contains('/'));

    if (hasPhoto) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        backgroundImage: NetworkImage(photoFileName!),
        onBackgroundImageError: (_, __) {},
        child: photoFileName!.startsWith('http') ? null : Text(_initials),
      );
    }

    return _initialsAvatar(context, scheme);
  }

  Widget _initialsAvatar(BuildContext context, ColorScheme scheme) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.sisPrimaryContainer.withValues(alpha: 0.85),
      child: Text(
        _initials.isNotEmpty ? _initials : '?',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: context.sisPrimary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
