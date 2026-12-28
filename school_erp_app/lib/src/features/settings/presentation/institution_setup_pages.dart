import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/settings/data/school_branding_repository.dart';
import 'package:school_erp_app/src/features/settings/data/school_settings_repository.dart';
import 'package:school_erp_app/src/features/system_owner/data/system_owner_repository.dart';
import 'package:school_erp_app/src/features/settings/presentation/school_settings_control_page.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_workflow_pages.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/settings/utils/refresh_school_branding.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

String institutionStructureRoute(String schoolId) {
  if (DeploymentConfig.singleInstitution) return '/settings/institution/structure';
  return '/system-owner/schools/$schoolId/structure';
}

String institutionProfileRoute(String schoolId) {
  if (DeploymentConfig.singleInstitution) return '/settings/institution/profile';
  return '/system-owner/schools/$schoolId/profile';
}

/// Existing-school configuration hub — platform administers each school.
class InstitutionSetupHubPage extends ConsumerWidget {
  const InstitutionSetupHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlatformAdmin = ref.watch(authSessionProvider)?.roles.contains(UserRole.superAdmin) ?? false;
    if (!isPlatformAdmin) {
      return ErpPageScaffold(
        title: context.l10n.setPlatformManagedSchoolsTitle,
        subtitle: context.l10n.setPlatformManagedSchoolsHint,
        showBack: true,
        child: ErpEmptyState(
          title: context.l10n.setPlatformManagedSchoolsTitle,
          icon: Icons.cloud_outlined,
          action: FilledButton(
            onPressed: () => context.go('/school-admin'),
            child: Text(context.l10n.sahAdminConsoleTitle),
          ),
        ),
      );
    }
    return const SchoolSettingsControlPage();
  }
}

class InstitutionStructureSetupPage extends ConsumerWidget {
  const InstitutionStructureSetupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolId = ref.watch(selectedSchoolIdProvider);
    return SystemOwnerSchoolStructureSetupPage(schoolId: schoolId);
  }
}

class InstitutionProfileEditPage extends ConsumerStatefulWidget {
  const InstitutionProfileEditPage({super.key, this.schoolId});

  final String? schoolId;

  @override
  ConsumerState<InstitutionProfileEditPage> createState() => _InstitutionProfileEditPageState();
}

class _InstitutionProfileEditPageState extends ConsumerState<InstitutionProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _registrationController = TextEditingController();
  final _regionController = TextEditingController();
  final _districtController = TextEditingController();
  final _wardController = TextEditingController();
  final _addressController = TextEditingController();
  bool _initialized = false;
  bool _submitting = false;
  bool _logoBusy = false;
  String? _logoUrl;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _registrationController.dispose();
    _regionController.dispose();
    _districtController.dispose();
    _wardController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _loadFromSchool(Map<String, dynamic> school, Map<String, dynamic> data) {
    if (_initialized) return;
    _nameController.text = RoleWorkflowKit.pick(school, ['name']);
    _phoneController.text = RoleWorkflowKit.pick(school, ['phone']);
    _emailController.text = RoleWorkflowKit.pick(school, ['email']);
    _registrationController.text = RoleWorkflowKit.pick(school, ['registrationNumber']);
    _regionController.text = RoleWorkflowKit.pick(school, ['region']);
    _districtController.text = RoleWorkflowKit.pick(school, ['district']);
    _wardController.text = RoleWorkflowKit.pick(school, ['ward']);
    _addressController.text = RoleWorkflowKit.pick(school, ['address']);
    final wl = data['whiteLabel'] is Map ? Map<String, dynamic>.from(data['whiteLabel'] as Map) : null;
    final branding = wl?['branding'] is Map
        ? Map<String, dynamic>.from(wl!['branding'] as Map)
        : data['branding'] is Map
            ? Map<String, dynamic>.from(data['branding'] as Map)
            : null;
    _logoUrl = branding?['logoUrl'] as String? ?? branding?['logo'] as String?;
    _initialized = true;
  }

  Future<void> _pickLogo(String schoolId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;

    setState(() => _logoBusy = true);
    try {
      final mime = switch (file.extension?.toLowerCase()) {
        'jpg' || 'jpeg' => 'image/jpeg',
        _ => 'image/png',
      };
      final branding = await ref.read(schoolBrandingRepositoryProvider).uploadLogo(
            schoolId,
            fileName: file.name,
            mimeType: mime,
            fileContent: base64Encode(file.bytes!),
          );
      _logoUrl = branding['logoUrl'] as String? ?? branding['logo'] as String?;
      invalidateSchoolBrandingProviders(ref, schoolId);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.setInstitutionLogoSaved);
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _logoBusy = false);
    }
  }

  Future<void> _removeLogo(String schoolId) async {
    setState(() => _logoBusy = true);
    try {
      await ref.read(schoolBrandingRepositoryProvider).removeLogo(schoolId);
      _logoUrl = null;
      invalidateSchoolBrandingProviders(ref, schoolId);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.setInstitutionLogoRemoved);
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _logoBusy = false);
    }
  }

  Future<void> _save(String schoolId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final payload = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'registrationNumber': _registrationController.text.trim(),
        'region': _regionController.text.trim(),
        'district': _districtController.text.trim(),
        'ward': _wardController.text.trim(),
        'address': _addressController.text.trim(),
      };
      final isSuperAdmin = ref.read(authSessionProvider)?.roles.contains(UserRole.superAdmin) ?? false;
      if (isSuperAdmin) {
        await ref.read(systemOwnerRepositoryProvider).updateSchool(schoolId, payload);
      } else {
        await ref.read(schoolSettingsRepositoryProvider).updateProfile(schoolId, payload);
      }
      invalidateSchoolSettingsDetail(ref, schoolId);
      invalidateSchoolBrandingProviders(ref, schoolId);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.setInstitutionProfileSaved);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String schoolId = widget.schoolId ?? ref.watch(selectedSchoolIdProvider);
    final async = ref.watch(schoolSettingsDetailProvider(schoolId));

    return ErpPageScaffold(
      title: context.l10n.setInstitutionProfileTitle,
      subtitle: context.l10n.setInstitutionProfileSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.soCouldNotLoadSchool,
          error: e,
          icon: Icons.apartment_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolSettingsDetailProvider(schoolId)),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (data) {
          final school = data['school'] is Map
              ? Map<String, dynamic>.from(data['school'] as Map)
              : <String, dynamic>{};
          _loadFromSchool(school, data);

          final resolvedLogo = resolveBrandingAssetUrl(_logoUrl);

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErpSectionCard(
                  title: context.l10n.setInstitutionLogoTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.setInstitutionLogoSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: resolvedLogo.isNotEmpty
                                ? Image.network(
                                    resolvedLogo,
                                    key: ValueKey(resolvedLogo),
                                    fit: BoxFit.cover,
                                    gaplessPlayback: false,
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Theme.of(context).colorScheme.outline,
                                    ),
                                  )
                                : Icon(Icons.school_outlined, color: Theme.of(context).colorScheme.outline),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _logoBusy ? null : () => _pickLogo(schoolId),
                                  icon: _logoBusy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Icon(Icons.upload_file_outlined, size: 18),
                                  label: Text(
                                    resolvedLogo.isEmpty
                                        ? context.l10n.setInstitutionLogoUpload
                                        : context.l10n.setInstitutionLogoReplace,
                                  ),
                                ),
                                if (resolvedLogo.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  OutlinedButton.icon(
                                    onPressed: _logoBusy ? null : () => _removeLogo(schoolId),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: Text(context.l10n.setInstitutionLogoRemove),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.soSchoolDetails,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(labelText: context.l10n.soSchoolName),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? context.l10n.soSchoolNameRequired : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _registrationController,
                        decoration: InputDecoration(labelText: context.l10n.soRegistration),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _phoneController,
                        decoration: InputDecoration(labelText: context.l10n.soPhone),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: context.l10n.email),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.soLocation,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _regionController,
                        decoration: InputDecoration(labelText: context.l10n.setInstitutionRegion),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _districtController,
                        decoration: InputDecoration(labelText: context.l10n.setInstitutionDistrict),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _wardController,
                        decoration: InputDecoration(labelText: context.l10n.setInstitutionWard),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _addressController,
                        decoration: InputDecoration(labelText: context.l10n.setInstitutionAddress),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: _submitting ? null : () => _save(schoolId),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(_submitting ? context.l10n.soSaving : context.l10n.setInstitutionSaveProfile),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
