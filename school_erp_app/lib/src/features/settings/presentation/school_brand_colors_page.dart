import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/settings/data/school_branding_repository.dart';
import 'package:school_erp_app/src/features/settings/domain/brand_theme_presets.dart';
import 'package:school_erp_app/src/features/settings/presentation/institution_setup_pages.dart';
import 'package:school_erp_app/src/features/settings/utils/refresh_school_branding.dart';
import 'package:school_erp_app/src/features/settings/utils/brand_contrast.dart';
import 'package:school_erp_app/src/features/settings/utils/brand_preset_l10n.dart';
import 'package:school_erp_app/src/features/settings/widgets/brand_color_field.dart';
import 'package:school_erp_app/src/features/settings/widgets/brand_portal_preview.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/theme_mode_provider.dart';

final schoolBrandingDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, schoolId) async {
  return ref.watch(schoolBrandingRepositoryProvider).getBranding(schoolId);
});

/// Industry-standard white-label center: identity, palette, contrast, live preview, appearance.
class SchoolBrandingCenterPage extends ConsumerStatefulWidget {
  const SchoolBrandingCenterPage({super.key});

  @override
  ConsumerState<SchoolBrandingCenterPage> createState() => _SchoolBrandingCenterPageState();
}

/// Route alias — settings link name kept for compatibility.
typedef SchoolBrandColorsPage = SchoolBrandingCenterPage;

class _SchoolBrandingCenterPageState extends ConsumerState<SchoolBrandingCenterPage> {
  static const _defaultPrimary = '#2563EB';
  static const _defaultSecondary = '#1E40AF';

  final _portalNameController = TextEditingController();

  String _primary = _defaultPrimary;
  String _secondary = _defaultSecondary;
  String _savedPrimary = _defaultPrimary;
  String _savedSecondary = _defaultSecondary;
  String _savedPortalName = '';
  String? _logoUrl;
  bool _initialized = false;
  bool _saving = false;
  Brightness _previewBrightness = Brightness.light;

  bool get _isDirty =>
      _primary.toUpperCase() != _savedPrimary.toUpperCase() ||
      _secondary.toUpperCase() != _savedSecondary.toUpperCase() ||
      _portalNameController.text.trim() != _savedPortalName.trim();

  @override
  void dispose() {
    _portalNameController.dispose();
    super.dispose();
  }

  void _load(Map<String, dynamic> data) {
    final logo = data['logoUrl'] as String? ?? data['logo'] as String?;
    final portalName = (data['appName'] as String? ?? data['schoolName'] as String? ?? '').trim();
    if (!_initialized) {
      _primary = (data['primaryColor'] as String? ?? _defaultPrimary).trim();
      _secondary = (data['secondaryColor'] as String? ?? _defaultSecondary).trim();
      if (!isValidBrandHex(_primary)) _primary = _defaultPrimary;
      if (!isValidBrandHex(_secondary)) _secondary = _defaultSecondary;
      _savedPrimary = _primary;
      _savedSecondary = _secondary;
      _portalNameController.text = portalName;
      _savedPortalName = portalName;
      _initialized = true;
    }
    if (logo != _logoUrl) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _logoUrl = logo);
      });
    }
  }

  void _applyPreset(BrandPalettePreset preset) {
    setState(() {
      _primary = preset.primary;
      _secondary = preset.secondary;
    });
  }

  void _discard() {
    setState(() {
      _primary = _savedPrimary;
      _secondary = _savedSecondary;
      _portalNameController.text = _savedPortalName;
    });
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_isDirty) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.brandUnsavedTitle),
        content: Text(context.l10n.brandUnsavedMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.brandDiscardChanges)),
        ],
      ),
    );
    return leave == true;
  }

  Future<void> _save(String schoolId) async {
    final l10n = context.l10n;
    if (!isValidBrandHex(_primary) || !isValidBrandHex(_secondary)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.schoolBrandColorsInvalidHex)));
      return;
    }

    final primaryColor = parseBrandHexColor(_primary)!;
    if (!brandMeetsWcagAa(Colors.white, primaryColor) && !brandMeetsWcagAa(const Color(0xFF0F172A), primaryColor)) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.brandContrastWarningTitle),
          content: Text(l10n.brandContrastWarningMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.brandSaveAnyway)),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(schoolBrandingRepositoryProvider).saveBranding(schoolId, {
        'primaryColor': normalizeBrandHex(_primary),
        'secondaryColor': normalizeBrandHex(_secondary),
        'appName': _portalNameController.text.trim(),
      });
      invalidateSchoolBrandingProviders(ref, schoolId);
      if (!mounted) return;
      setState(() {
        _savedPrimary = normalizeBrandHex(_primary);
        _savedSecondary = normalizeBrandHex(_secondary);
        _savedPortalName = _portalNameController.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.schoolBrandColorsSaved)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _contrastChip(BuildContext context, Color fg, Color bg, String label) {
    final ok = brandMeetsWcagAa(fg, bg);
    return Chip(
      avatar: Icon(ok ? Icons.check_circle_outline : Icons.warning_amber_outlined, size: 16),
      label: Text('$label · ${brandContrastLabel(fg, bg)}'),
      backgroundColor: ok
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35)
          : Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.45),
    );
  }

  Widget _buildForm(BuildContext context, String schoolId) {
    final l10n = context.l10n;
    final primaryColor = parseBrandHexColor(_primary)!;
    final activePreset = activePresetId(_primary, _secondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpSectionCard(
          title: l10n.brandIdentityTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandIdentityHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _portalNameController,
                decoration: InputDecoration(
                  labelText: l10n.brandPortalNameLabel,
                  hintText: l10n.brandPortalNameHint,
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () => context.push(institutionProfileRoute(schoolId)),
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.brandManageLogo),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.brandPalettePresetsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandPalettePresetsHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in brandPalettePresets)
                    FilterChip(
                      label: Text(brandPresetLabel(l10n, preset.labelKey)),
                      selected: activePreset == preset.id,
                      avatar: CircleAvatar(
                        backgroundColor: parseBrandHexColor(preset.primary),
                        radius: 8,
                      ),
                      onSelected: (_) => _applyPreset(preset),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.schoolBrandColorsPickTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrandColorField(
                label: l10n.schoolBrandColorsPrimary,
                helperText: l10n.schoolBrandColorsPrimaryHint,
                value: _primary,
                onChanged: (v) => setState(() => _primary = v),
              ),
              const Divider(height: AppSpacing.lg),
              BrandColorField(
                label: l10n.schoolBrandColorsSecondary,
                helperText: l10n.schoolBrandColorsSecondaryHint,
                value: _secondary,
                onChanged: (v) => setState(() => _secondary = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _contrastChip(context, Colors.white, primaryColor, l10n.brandContrastOnPrimary),
                  _contrastChip(context, const Color(0xFF0F172A), primaryColor, l10n.brandContrastDarkOnPrimary),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.brandDocumentsPageTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brandDocumentsCenterHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () => context.push('/settings/branding/documents'),
                icon: const Icon(Icons.description_outlined),
                label: Text(l10n.brandDocumentsOpenSettings),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.appearanceColorSchemeTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.appearanceColorSchemeHint, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight), icon: const Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark), icon: const Icon(Icons.dark_mode_outlined)),
                  ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem), icon: const Icon(Icons.brightness_auto_outlined)),
                ],
                selected: {ref.watch(themeModeProvider)},
                onSelectionChanged: (selected) {
                  ref.read(themeModeProvider.notifier).setMode(selected.first);
                },
              ),
            ],
          ),
        ),
        if (!ResponsiveBreakpoints.of(context).largerThan(TABLET)) ...[
          const SizedBox(height: AppSpacing.lg),
          _buildPreviewPanel(context),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  Widget _buildPreviewPanel(BuildContext context) {
    final l10n = context.l10n;
    final portalName = _portalNameController.text.trim().isEmpty
        ? l10n.brandPreviewFallbackName
        : _portalNameController.text.trim();

    return ErpSectionCard(
      title: l10n.schoolBrandColorsPreviewTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<Brightness>(
            segments: [
              ButtonSegment(value: Brightness.light, label: Text(l10n.themeLight)),
              ButtonSegment(value: Brightness.dark, label: Text(l10n.themeDark)),
            ],
            selected: {_previewBrightness},
            onSelectionChanged: (v) => setState(() => _previewBrightness = v.first),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 280,
            child: BrandPortalPreview(
              primaryHex: _primary,
              secondaryHex: _secondary,
              portalName: portalName,
              logoUrl: _logoUrl,
              brightness: _previewBrightness,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.brandLivePreviewHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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
    final wide = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _confirmDiscardIfNeeded() && context.mounted) {
          context.pop();
        }
      },
      child: ErpPageScaffold(
        title: l10n.brandCenterTitle,
        subtitle: l10n.brandCenterSubtitle,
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
            icon: Icons.palette_outlined,
            action: FilledButton(
              onPressed: () => ref.invalidate(schoolBrandingDetailProvider(schoolId)),
              child: Text(l10n.retry),
            ),
          ),
          data: (data) {
            _load(data);
            final form = _buildForm(context, schoolId);
            if (!wide) return form;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: SingleChildScrollView(child: form)),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(child: _buildPreviewPanel(context)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
