import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/settings/data/school_branding_repository.dart';
import 'package:school_erp_app/src/features/settings/domain/school_document_branding.dart';
import 'package:school_erp_app/src/features/settings/presentation/school_brand_colors_page.dart';
import 'package:school_erp_app/src/features/settings/utils/refresh_school_branding.dart';
import 'package:school_erp_app/src/features/settings/widgets/brand_document_preview.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SchoolDocumentBrandingPage extends ConsumerStatefulWidget {
  const SchoolDocumentBrandingPage({super.key});

  @override
  ConsumerState<SchoolDocumentBrandingPage> createState() => _SchoolDocumentBrandingPageState();
}

class _SchoolDocumentBrandingPageState extends ConsumerState<SchoolDocumentBrandingPage> {
  final _letterheadAddress = TextEditingController();
  final _registrationNumber = TextEditingController();
  final _documentFooter = TextEditingController();
  final _admissionTitle = TextEditingController();
  final _admissionFooter = TextEditingController();
  final _staffTitle = TextEditingController();
  final _staffFooter = TextEditingController();
  final _gatePassTitle = TextEditingController();
  final _gatePassNotice = TextEditingController();

  SchoolDocumentBranding _saved = const SchoolDocumentBranding();
  SchoolDocumentBranding _draft = const SchoolDocumentBranding();
  String _schoolName = '';
  String _primary = '#2563EB';
  String _defaultAddress = '';
  String? _logoUrl;
  bool _showLogo = true;
  bool _initialized = false;
  bool _saving = false;
  BrandDocumentType _previewType = BrandDocumentType.admission;

  bool get _isDirty => _draft.toJson().toString() != _saved.toJson().toString() || _showLogo != _saved.showLogoOnDocuments;

  @override
  void dispose() {
    for (final c in [
      _letterheadAddress,
      _registrationNumber,
      _documentFooter,
      _admissionTitle,
      _admissionFooter,
      _staffTitle,
      _staffFooter,
      _gatePassTitle,
      _gatePassNotice,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(Map<String, dynamic> data) {
    if (!_initialized) {
      _schoolName = (data['appName'] as String? ?? data['schoolName'] as String? ?? '').trim();
      _primary = (data['primaryColor'] as String? ?? '#2563EB').trim();
      final doc = SchoolDocumentBranding.fromJson(
        data['documentBranding'] is Map ? Map<String, dynamic>.from(data['documentBranding'] as Map) : null,
      );
      _saved = doc;
      _draft = doc;
      _showLogo = doc.showLogoOnDocuments;
      _applyToControllers(doc);
      _initialized = true;
    }
    final logo = data['logoUrl'] as String? ?? data['logo'] as String?;
    if (logo != _logoUrl) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _logoUrl = logo);
      });
    }
  }

  void _applyToControllers(SchoolDocumentBranding doc) {
    _letterheadAddress.text = doc.letterheadAddress;
    _registrationNumber.text = doc.registrationNumber;
    _documentFooter.text = doc.documentFooterText;
    _admissionTitle.text = doc.admissionFormTitle;
    _admissionFooter.text = doc.admissionFormFooter;
    _staffTitle.text = doc.staffFormTitle;
    _staffFooter.text = doc.staffFormFooter;
    _gatePassTitle.text = doc.gatePassTitle;
    _gatePassNotice.text = doc.gatePassNotice;
  }

  SchoolDocumentBranding _readDraft() {
    return SchoolDocumentBranding(
      letterheadAddress: _letterheadAddress.text.trim(),
      registrationNumber: _registrationNumber.text.trim(),
      documentFooterText: _documentFooter.text.trim(),
      admissionFormTitle: _admissionTitle.text.trim(),
      admissionFormFooter: _admissionFooter.text.trim(),
      staffFormTitle: _staffTitle.text.trim(),
      staffFormFooter: _staffFooter.text.trim(),
      gatePassTitle: _gatePassTitle.text.trim(),
      gatePassNotice: _gatePassNotice.text.trim(),
      showLogoOnDocuments: _showLogo,
    );
  }

  void _syncDraft() => setState(() => _draft = _readDraft());

  void _discard() {
    setState(() {
      _draft = _saved;
      _showLogo = _saved.showLogoOnDocuments;
      _applyToControllers(_saved);
    });
  }

  Future<void> _save(String schoolId) async {
    setState(() => _saving = true);
    try {
      final payload = _readDraft();
      await ref.read(schoolBrandingRepositoryProvider).saveBranding(schoolId, {
        'documentBranding': payload.toJson(),
      });
      invalidateSchoolBrandingProviders(ref, schoolId);
      if (!mounted) return;
      setState(() => _saved = payload);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brandDocumentsSaved)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
      maxLines: maxLines,
      onChanged: (_) => _syncDraft(),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.l10n;
    final draft = _draft;
    final wide = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpSectionCard(
          title: l10n.brandDocumentsLetterheadTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandDocumentsLetterheadHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _letterheadAddress,
                label: l10n.brandDocumentsAddressLabel,
                hint: _defaultAddress.isEmpty ? l10n.brandDocumentsAddressHint : _defaultAddress,
              ),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _registrationNumber,
                label: l10n.brandDocumentsRegNoLabel,
                hint: l10n.brandDocumentsRegNoHint,
              ),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _documentFooter,
                label: l10n.brandDocumentsFooterLabel,
                hint: SchoolDocumentBranding.defaultFooter,
                maxLines: 2,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.brandDocumentsShowLogo),
                subtitle: Text(l10n.brandDocumentsShowLogoHint),
                value: _showLogo,
                onChanged: (v) => setState(() {
                  _showLogo = v;
                  _syncDraft();
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.brandDocumentsAdmissionTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandDocumentsAdmissionHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _admissionTitle,
                label: l10n.brandDocumentsFormTitleLabel,
                hint: SchoolDocumentBranding.defaultAdmissionTitle,
              ),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _admissionFooter,
                label: l10n.brandDocumentsFormFooterLabel,
                hint: l10n.brandDocumentsFormFooterHint,
                maxLines: 2,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.brandDocumentsStaffTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandDocumentsStaffHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _staffTitle,
                label: l10n.brandDocumentsFormTitleLabel,
                hint: SchoolDocumentBranding.defaultStaffTitle,
              ),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _staffFooter,
                label: l10n.brandDocumentsFormFooterLabel,
                hint: l10n.brandDocumentsFormFooterHint,
                maxLines: 2,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.brandDocumentsGatePassTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandDocumentsGatePassHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _gatePassTitle,
                label: l10n.brandDocumentsFormTitleLabel,
                hint: SchoolDocumentBranding.defaultGatePassTitle,
              ),
              const SizedBox(height: AppSpacing.md),
              _textField(
                controller: _gatePassNotice,
                label: l10n.brandDocumentsGatePassNoticeLabel,
                hint: SchoolDocumentBranding.defaultGatePassNotice,
                maxLines: 3,
              ),
            ],
          ),
        ),
        if (!wide) ...[
          const SizedBox(height: AppSpacing.lg),
          _buildPreview(context, draft),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );

    if (!wide) return form;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: SingleChildScrollView(child: form)),
        const SizedBox(width: AppSpacing.lg),
        Expanded(flex: 2, child: SingleChildScrollView(child: _buildPreview(context, draft))),
      ],
    );
  }

  Widget _buildPreview(BuildContext context, SchoolDocumentBranding draft) {
    final l10n = context.l10n;
    final name = _schoolName.isEmpty ? l10n.brandPreviewFallbackName : _schoolName;

    return ErpSectionCard(
      title: l10n.brandDocumentsPreviewTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<BrandDocumentType>(
            segments: [
              ButtonSegment(value: BrandDocumentType.admission, label: Text(l10n.brandDocumentsTabAdmission)),
              ButtonSegment(value: BrandDocumentType.staff, label: Text(l10n.brandDocumentsTabStaff)),
              ButtonSegment(value: BrandDocumentType.gatePass, label: Text(l10n.brandDocumentsTabGatePass)),
            ],
            selected: {_previewType},
            onSelectionChanged: (v) => setState(() => _previewType = v.first),
          ),
          const SizedBox(height: AppSpacing.md),
          BrandDocumentPreview(
            type: _previewType,
            schoolName: name,
            primaryHex: _primary,
            logoUrl: _logoUrl,
            address: draft.letterheadAddress.isNotEmpty ? draft.letterheadAddress : _defaultAddress,
            registrationNumber: draft.registrationNumber,
            documentBranding: draft,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.brandDocumentsPreviewHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schoolId = ref.watch(selectedSchoolIdProvider);
    final brandingAsync = ref.watch(schoolBrandingDetailProvider(schoolId));
    final schoolCtx = ref.watch(schoolContextProvider).valueOrNull;
    _defaultAddress = schoolCtx?.school.address ?? '';

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.brandUnsavedTitle),
            content: Text(l10n.brandUnsavedMessage),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.brandDiscardChanges)),
            ],
          ),
        );
        if (leave == true && context.mounted) context.pop();
      },
      child: ErpPageScaffold(
        title: l10n.brandDocumentsPageTitle,
        subtitle: l10n.brandDocumentsPageSubtitle,
        showBack: true,
        scrollBody: false,
        actions: [
          if (_isDirty)
            TextButton(onPressed: _saving ? null : _discard, child: Text(l10n.brandDiscardChanges)),
          FilledButton(
            onPressed: _saving || !_isDirty ? null : () => _save(schoolId),
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.save),
          ),
        ],
        child: brandingAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErpEmptyState(
            title: l10n.error,
            error: e,
            icon: Icons.description_outlined,
            action: FilledButton(
              onPressed: () => ref.invalidate(schoolBrandingDetailProvider(schoolId)),
              child: Text(l10n.retry),
            ),
          ),
          data: (data) {
            _load(data);
            return _buildForm(context);
          },
        ),
      ),
    );
  }
}
