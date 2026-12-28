import 'package:flutter/material.dart';
import 'package:school_erp_app/src/features/settings/domain/school_document_branding.dart';
import 'package:school_erp_app/src/features/settings/widgets/brand_color_field.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Mini preview of a printable document (admission, staff, gate pass).
class BrandDocumentPreview extends StatelessWidget {
  const BrandDocumentPreview({
    super.key,
    required this.type,
    required this.schoolName,
    required this.primaryHex,
    this.logoUrl,
    this.address = '',
    this.registrationNumber = '',
    required this.documentBranding,
  });

  final BrandDocumentType type;
  final String schoolName;
  final String primaryHex;
  final String? logoUrl;
  final String address;
  final String registrationNumber;
  final SchoolDocumentBranding documentBranding;

  String _title() => switch (type) {
        BrandDocumentType.admission => documentBranding.resolvedAdmissionTitle(),
        BrandDocumentType.staff => documentBranding.resolvedStaffTitle(),
        BrandDocumentType.gatePass => documentBranding.resolvedGatePassTitle(),
      };

  String _refLabel() => switch (type) {
        BrandDocumentType.admission => 'Admission #',
        BrandDocumentType.staff => 'Employee #',
        BrandDocumentType.gatePass => 'Gate pass #',
      };

  String _sampleRef() => switch (type) {
        BrandDocumentType.admission => 'ADM-2026-0142',
        BrandDocumentType.staff => 'EMP-0048',
        BrandDocumentType.gatePass => 'GP-48291',
      };

  List<String> _sampleFields() => switch (type) {
        BrandDocumentType.admission => ['Full name: Amina J. Mwangi', 'Class: Form 2 · Stream A'],
        BrandDocumentType.staff => ['Full name: John S. Kimaro', 'Department: Administration'],
        BrandDocumentType.gatePass => ['Student: Amina J. Mwangi', 'Departure: 18 Jun 2026'],
      };

  @override
  Widget build(BuildContext context) {
    final primary = parseBrandHexColor(primaryHex) ?? Theme.of(context).colorScheme.primary;
    final scheme = Theme.of(context).colorScheme;
    final reg = registrationNumber.trim().isNotEmpty ? registrationNumber.trim() : 'REG-0001';
    final addr = address.trim().isNotEmpty ? address.trim() : 'Dar es Salaam, Tanzania';
    final resolvedLogo = resolveBrandingAssetUrl(logoUrl);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: primary,
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (documentBranding.showLogoOnDocuments)
                  resolvedLogo.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            resolvedLogo,
                            key: ValueKey(resolvedLogo),
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            gaplessPlayback: false,
                            errorBuilder: (_, __, ___) => CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              child: const Icon(Icons.school_outlined, size: 16, color: Colors.white),
                            ),
                          ),
                        )
                      : CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: const Icon(Icons.school_outlined, size: 16, color: Colors.white),
                        )
                else
                  const SizedBox(width: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schoolName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        addr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                      Text(
                        'Reg. No: $reg',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_title(), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$_refLabel ${_sampleRef()}', style: Theme.of(context).textTheme.bodySmall),
                const Divider(height: AppSpacing.lg),
                for (final line in _sampleFields())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(line, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                if (type == BrandDocumentType.gatePass) ...[
                  const SizedBox(height: 4),
                  Text(
                    documentBranding.resolvedGatePassNotice(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(child: _sigLine(context, type == BrandDocumentType.gatePass ? 'Security' : 'Signature')),
                    const SizedBox(width: 12),
                    Expanded(child: _sigLine(context, type == BrandDocumentType.gatePass ? 'Guardian' : 'Official')),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  documentBranding.resolvedFooter(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sigLine(BuildContext context, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
