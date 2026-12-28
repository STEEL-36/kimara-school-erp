import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/settings/data/school_branding_repository.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/settings/data/school_settings_repository.dart';
import 'package:school_erp_app/src/features/system_owner/data/system_owner_repository.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final _structureTypesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(systemOwnerRepositoryProvider).listStructureTypes();
});

Map<String, dynamic> _jsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Map<String, dynamic>> _jsonMapList(dynamic value) {
  if (value is! List) return const [];
  return [for (final item in value) if (item is Map) Map<String, dynamic>.from(item)];
}

String _schoolId(Map<String, dynamic> item) =>
    RoleWorkflowKit.pick(item, ['id', 'schoolId'], fallback: '');

class SystemOwnerSchoolsPage extends ConsumerWidget {
  const SystemOwnerSchoolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RoleWorkflowKit.listPage(
      title: context.l10n.soSchoolsTitle,
      subtitle: context.l10n.soSchoolsSubtitle,
      itemsAsync: ref.watch(systemSchoolsProvider),
      onRetry: () => ref.invalidate(systemSchoolsProvider),
      emptyIcon: Icons.domain_outlined,
      createLabel: context.l10n.soCreateSchool,
      onCreate: () => context.push('/system-owner/schools/create'),
      itemTitle: (item) => RoleWorkflowKit.pick(item, ['name', 'schoolName']),
      itemSubtitle: (item) {
        final type = RoleWorkflowKit.pick(item, ['structureTypeLabel', 'structureType']);
        final location = RoleWorkflowKit.pick(item, ['location', 'region'], fallback: '');
        final active = item['isActive'] == false ? context.l10n.sahInactive : context.l10n.soActive;
        return location.isEmpty ? '$type · $active' : '$type · $location · $active';
      },
      trailing: (item) {
        if (item['isActive'] == false) {
          return Icon(Icons.domain_disabled_outlined, color: Theme.of(context).colorScheme.outline);
        }
        return const Icon(Icons.chevron_right);
      },
      onTap: (item) {
        final id = _schoolId(item);
        if (id.isEmpty) return;
        context.push('/system-owner/schools/$id');
      },
    );
  }
}

class SystemOwnerSchoolCreatePage extends ConsumerStatefulWidget {
  const SystemOwnerSchoolCreatePage({super.key});

  @override
  ConsumerState<SystemOwnerSchoolCreatePage> createState() => _SystemOwnerSchoolCreatePageState();
}

class _SystemOwnerSchoolCreatePageState extends ConsumerState<SystemOwnerSchoolCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _structureType;
  bool _submitting = false;
  PlatformFile? _logoFile;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;
    setState(() => _logoFile = file);
  }

  Future<void> _uploadLogo(String schoolId) async {
    final file = _logoFile;
    if (file?.bytes == null) return;

    final mime = switch (file!.extension?.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      _ => 'image/png',
    };
    await ref.read(schoolBrandingRepositoryProvider).uploadLogo(
          schoolId,
          fileName: file.name,
          mimeType: mime,
          fileContent: base64Encode(file.bytes!),
        );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _structureType == null) return;
    setState(() => _submitting = true);
    try {
      final created = await ref.read(systemOwnerRepositoryProvider).createSchool({
        'name': _nameController.text.trim(),
        'structureType': _structureType,
      });
      ref.invalidate(systemSchoolsProvider);
      if (!mounted) return;
      final school = _jsonMap(created['school']);
      final id = RoleWorkflowKit.pick(school, ['id'], fallback: '');
      if (id.isNotEmpty && _logoFile != null) {
        try {
          await _uploadLogo(id);
        } catch (e) {
          if (mounted) {
            RoleWorkflowKit.snack(context, apiErrorMessage(e));
          }
        }
      }
      RoleWorkflowKit.snack(context, context.l10n.soSchoolCreated);
      if (id.isNotEmpty) {
        context.go('/system-owner/schools/$id');
      } else {
        context.go('/system-owner/schools');
      }
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typesAsync = ref.watch(_structureTypesProvider);

    return ErpPageScaffold(
      title: context.l10n.soCreateSchool,
      subtitle: context.l10n.soCreateSchoolSubtitle,
      showBack: true,
      child: typesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.soCouldNotLoadStructureTypes,
          error: e,
          icon: Icons.account_tree_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(_structureTypesProvider),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (types) {
          if (_structureType == null && types.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _structureType == null) {
                setState(() => _structureType = types.first['code'] as String?);
              }
            });
          }
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErpSectionCard(
                  title: context.l10n.soSchoolDetails,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: context.l10n.soSchoolName,
                          hintText: context.l10n.soSchoolNameHint,
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.soSchoolNameRequired : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        key: ValueKey(_structureType ?? 'structure-type'),
                        initialValue: _structureType,
                        decoration: InputDecoration(labelText: context.l10n.soStructureType),
                        items: [
                          for (final type in types)
                            DropdownMenuItem<String>(
                              value: type['code'] as String?,
                              child: Text(type['label'] as String? ?? type['code'] as String? ?? context.l10n.soType),
                            ),
                        ],
                        onChanged: _submitting
                            ? null
                            : (value) => setState(() => _structureType = value),
                        validator: (v) => v == null || v.isEmpty ? context.l10n.soChooseStructureType : null,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        context.l10n.setInstitutionLogoTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.l10n.setInstitutionLogoSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          if (_logoFile?.bytes != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                _logoFile!.bytes!,
                                width: 72,
                                height: 72,
                                fit: BoxFit.contain,
                              ),
                            )
                          else
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.image_outlined,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          const SizedBox(width: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: _submitting ? null : _pickLogo,
                            icon: const Icon(Icons.upload_outlined, size: 18),
                            label: Text(
                              _logoFile == null
                                  ? context.l10n.setInstitutionLogoUpload
                                  : context.l10n.setInstitutionLogoReplace,
                            ),
                          ),
                          if (_logoFile != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            TextButton(
                              onPressed: _submitting ? null : () => setState(() => _logoFile = null),
                              child: Text(context.l10n.setInstitutionLogoRemove),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (_structureType != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  ErpSectionCard(
                    title: context.l10n.soTemplatePreview,
                    subtitle: context.l10n.soTemplatePreviewSubtitle,
                    child: Builder(
                      builder: (context) {
                        final selected = types.firstWhere(
                          (t) => t['code'] == _structureType,
                          orElse: () => const {},
                        );
                        final classes = _jsonMapList(selected['previewClasses']);
                        if (classes.isEmpty) {
                          return Text(context.l10n.soNoPreviewClasses);
                        }
                        return Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final cls in classes)
                              Chip(
                                label: Text(RoleWorkflowKit.pick(cls, ['className', 'name'])),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_business_outlined, size: 18),
                  label: Text(_submitting ? context.l10n.soCreating : context.l10n.soCreateSchool),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SystemOwnerSchoolDetailPage extends ConsumerWidget {
  const SystemOwnerSchoolDetailPage({
    super.key,
    required this.schoolId,
    this.structureRoute,
    this.profileRoute,
    this.title,
    this.subtitle,
  });

  final String schoolId;
  final String? structureRoute;
  final String? profileRoute;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(systemOwnerSchoolProvider(schoolId));

    return ErpPageScaffold(
      title: title ?? context.l10n.soSchool,
      subtitle: subtitle ?? context.l10n.soSchoolSubtitle,
      showBack: true,
      actions: [
        if (profileRoute != null)
          OutlinedButton.icon(
            onPressed: () => context.push(profileRoute!),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(context.l10n.setInstitutionEditProfile),
          ),
        FilledButton.tonalIcon(
          onPressed: () => context.push(structureRoute ?? '/system-owner/schools/$schoolId/structure'),
          icon: const Icon(Icons.tune_outlined, size: 18),
          label: Text(context.l10n.soStructureSetup),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.soCouldNotLoadSchool,
          error: e,
          icon: Icons.domain_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(systemOwnerSchoolProvider(schoolId)),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (data) => _SchoolDetailBody(data: data, schoolId: schoolId),
      ),
    );
  }
}

class _SchoolDetailBody extends StatelessWidget {
  const _SchoolDetailBody({required this.data, required this.schoolId});

  final Map<String, dynamic> data;
  final String schoolId;

  @override
  Widget build(BuildContext context) {
    final school = _jsonMap(data['school']);
    final structure = _jsonMap(data['structure']);
    final modules = _jsonMapList(data['modules']);
    final classes = _jsonMapList(data['classes']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpSectionCard(
          title: RoleWorkflowKit.pick(school, ['name'], fallback: context.l10n.soSchool),
          subtitle: RoleWorkflowKit.pick(school, ['structureTypeLabel', 'structureType']),
          child: Column(
            children: [
              _DetailRow(label: context.l10n.soStatus, value: school['isActive'] == false ? context.l10n.sahInactive : context.l10n.soActive),
              _DetailRow(label: context.l10n.soLocation, value: RoleWorkflowKit.pick(school, ['location', 'address', 'region'])),
              _DetailRow(label: context.l10n.soPhone, value: RoleWorkflowKit.pick(school, ['phone'])),
              _DetailRow(label: context.l10n.email, value: RoleWorkflowKit.pick(school, ['email'])),
              _DetailRow(label: context.l10n.soRegistration, value: RoleWorkflowKit.pick(school, ['registrationNumber'])),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.soStructureModules,
          subtitle: context.l10n.soStructureModulesSubtitle,
          child: Column(
            children: [
              for (final entry in [
                (context.l10n.navBoarding, structure['boardingEnabled'] == true),
                (context.l10n.navTransport, structure['transportEnabled'] == true),
                (context.l10n.navHealth, structure['healthEnabled'] != false),
                (context.l10n.navDiscipline, structure['disciplineEnabled'] != false),
                (context.l10n.soLibrary, structure['libraryEnabled'] == true),
                (context.l10n.soSecurity, structure['securityEnabled'] == true),
              ])
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.$1),
                  value: entry.$2,
                  onChanged: null,
                ),
            ],
          ),
        ),
        if (modules.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: context.l10n.soErpModules,
            child: Column(
              children: [
                for (final module in modules)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(RoleWorkflowKit.pick(module, ['moduleName', 'moduleCode'])),
                    subtitle: Text(RoleWorkflowKit.pick(module, ['moduleCode'])),
                    value: module['enabled'] == true,
                    onChanged: null,
                  ),
              ],
            ),
          ),
        ],
        if (classes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: context.l10n.soClasses,
            subtitle: context.l10n.soAcademicLevels('${classes.length}'),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cls in classes)
                  Chip(label: Text(RoleWorkflowKit.pick(cls, ['className', 'name']))),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        SchoolLifecyclePanel(
          schoolId: schoolId,
          schoolName: RoleWorkflowKit.pick(school, ['name'], fallback: context.l10n.soSchool),
          isActive: school['isActive'] != false,
        ),
      ],
    );
  }
}

class SchoolLifecyclePanel extends ConsumerStatefulWidget {
  const SchoolLifecyclePanel({
    super.key,
    required this.schoolId,
    required this.schoolName,
    required this.isActive,
  });

  final String schoolId;
  final String schoolName;
  final bool isActive;

  @override
  ConsumerState<SchoolLifecyclePanel> createState() => _SchoolLifecyclePanelState();
}

class _SchoolLifecyclePanelState extends ConsumerState<SchoolLifecyclePanel> {
  bool _busy = false;

  Future<void> _confirmSuspend() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.soSuspendSchool),
        content: Text(context.l10n.soSuspendSchoolConfirm(widget.schoolName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.soSuspendSchool)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(systemOwnerRepositoryProvider).suspendSchool(widget.schoolId);
      ref.invalidate(systemOwnerSchoolProvider(widget.schoolId));
      ref.invalidate(systemSchoolsProvider);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.soSchoolSuspended);
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _activate() async {
    setState(() => _busy = true);
    try {
      await ref.read(systemOwnerRepositoryProvider).activateSchool(widget.schoolId);
      ref.invalidate(systemOwnerSchoolProvider(widget.schoolId));
      ref.invalidate(systemSchoolsProvider);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.soSchoolActivated);
    } catch (e) {
      if (!mounted) return;
      RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.soDeleteSchool),
        content: Text(context.l10n.soDeleteSchoolConfirm(widget.schoolName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.soDeleteSchool),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _runDelete(force: false);
  }

  Future<void> _confirmForceDelete() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final matches = controller.text.trim() == widget.schoolName.trim();
          return AlertDialog(
            title: Text(context.l10n.soDeleteSchoolForceTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.soDeleteSchoolForceConfirm(widget.schoolName)),
                const SizedBox(height: AppSpacing.md),
                Text(context.l10n.soDeleteSchoolTypeName),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(hintText: widget.schoolName),
                  onChanged: (_) => setDialogState(() {}),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                ),
                onPressed: matches ? () => Navigator.pop(ctx, true) : null,
                child: Text(context.l10n.soDeleteSchool),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (ok != true || !mounted) return;
    await _runDelete(force: true);
  }

  Future<void> _runDelete({required bool force}) async {
    setState(() => _busy = true);
    try {
      await ref.read(systemOwnerRepositoryProvider).deleteSchool(widget.schoolId, force: force);
      ref.invalidate(systemOwnerSchoolProvider(widget.schoolId));
      ref.invalidate(systemSchoolsProvider);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.soSchoolDeleted);
      context.go('/system-owner/schools');
    } catch (e) {
      if (!mounted) return;
      final message = apiErrorMessage(e);
      if (!force && message.toLowerCase().contains('student')) {
        await _confirmForceDelete();
        return;
      }
      RoleWorkflowKit.snack(context, message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.soSchoolLifecycleTitle,
      subtitle: context.l10n.soSchoolLifecycleSubtitle,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          if (widget.isActive)
            OutlinedButton.icon(
              onPressed: _busy ? null : _confirmSuspend,
              icon: const Icon(Icons.pause_circle_outline, size: 18),
              label: Text(context.l10n.soSuspendSchool),
            )
          else
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _activate,
              icon: const Icon(Icons.play_circle_outline, size: 18),
              label: Text(context.l10n.soActivateSchool),
            ),
          OutlinedButton.icon(
            onPressed: _busy ? null : _confirmDelete,
            icon: Icon(Icons.delete_outline, size: 18, color: Theme.of(context).colorScheme.error),
            label: Text(
              context.l10n.soDeleteSchool,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty || value == '—') return const SizedBox.shrink();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}

class SystemOwnerSchoolStructureSetupPage extends ConsumerStatefulWidget {
  const SystemOwnerSchoolStructureSetupPage({super.key, required this.schoolId});

  final String schoolId;

  @override
  ConsumerState<SystemOwnerSchoolStructureSetupPage> createState() =>
      _SystemOwnerSchoolStructureSetupPageState();
}

class _SystemOwnerSchoolStructureSetupPageState extends ConsumerState<SystemOwnerSchoolStructureSetupPage> {
  bool _prePrimaryEnabled = false;
  bool _primaryEnabled = false;
  bool _secondaryEnabled = false;
  bool _aLevelEnabled = false;
  bool _boardingEnabled = false;
  bool _transportEnabled = false;
  bool _healthEnabled = true;
  bool _disciplineEnabled = true;
  bool _libraryEnabled = false;
  bool _securityEnabled = false;
  bool _initialized = false;
  bool _submitting = false;

  void _loadFromStructure(Map<String, dynamic> structure) {
    if (_initialized) return;
    _prePrimaryEnabled = structure['prePrimaryEnabled'] == true;
    _primaryEnabled = structure['primaryEnabled'] == true;
    _secondaryEnabled = structure['secondaryEnabled'] == true;
    _aLevelEnabled = structure['aLevelEnabled'] == true;
    _boardingEnabled = structure['boardingEnabled'] == true;
    _transportEnabled = structure['transportEnabled'] == true;
    _healthEnabled = structure['healthEnabled'] != false;
    _disciplineEnabled = structure['disciplineEnabled'] != false;
    _libraryEnabled = structure['libraryEnabled'] == true;
    _securityEnabled = structure['securityEnabled'] == true;
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_prePrimaryEnabled && !_primaryEnabled && !_secondaryEnabled && !_aLevelEnabled) {
      RoleWorkflowKit.snack(context, context.l10n.setInstitutionAcademicBandRequired);
      return;
    }
    setState(() => _submitting = true);
    try {
      final isSuperAdmin = ref.read(authSessionProvider)?.roles.contains(UserRole.superAdmin) ?? false;
      if (isSuperAdmin) {
        await ref.read(systemOwnerRepositoryProvider).updateSchoolStructure(
              widget.schoolId,
              prePrimaryEnabled: _prePrimaryEnabled,
              primaryEnabled: _primaryEnabled,
              secondaryEnabled: _secondaryEnabled,
              aLevelEnabled: _aLevelEnabled,
              boardingEnabled: _boardingEnabled,
              transportEnabled: _transportEnabled,
              healthEnabled: _healthEnabled,
              disciplineEnabled: _disciplineEnabled,
              libraryEnabled: _libraryEnabled,
              securityEnabled: _securityEnabled,
            );
      } else {
        await ref.read(schoolSettingsRepositoryProvider).updateStructure(
              widget.schoolId,
              prePrimaryEnabled: _prePrimaryEnabled,
              primaryEnabled: _primaryEnabled,
              secondaryEnabled: _secondaryEnabled,
              aLevelEnabled: _aLevelEnabled,
              boardingEnabled: _boardingEnabled,
              transportEnabled: _transportEnabled,
              healthEnabled: _healthEnabled,
              disciplineEnabled: _disciplineEnabled,
              libraryEnabled: _libraryEnabled,
              securityEnabled: _securityEnabled,
            );
      }
      invalidateSchoolSettingsDetail(ref, widget.schoolId);
      if (!mounted) return;
      RoleWorkflowKit.snack(context, context.l10n.soStructureUpdated);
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
    final async = ref.watch(schoolSettingsDetailProvider(widget.schoolId));

    return ErpPageScaffold(
      title: context.l10n.soStructureSetup,
      subtitle: context.l10n.soStructureSetupSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.soCouldNotLoadSchoolStructure,
          error: e,
          icon: Icons.tune_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolSettingsDetailProvider(widget.schoolId)),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (data) {
          final school = _jsonMap(data['school']);
          final structure = _jsonMap(data['structure']);
          _loadFromStructure(structure);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: context.l10n.setInstitutionAcademicBandsTitle,
                subtitle: context.l10n.setInstitutionAcademicBandsSubtitle,
                child: Column(
                  children: [
                    _StructureToggle(
                      title: context.l10n.setInstitutionPrePrimary,
                      subtitle: context.l10n.setInstitutionPrePrimarySubtitle,
                      value: _prePrimaryEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _prePrimaryEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.setInstitutionPrimary,
                      subtitle: context.l10n.setInstitutionPrimarySubtitle,
                      value: _primaryEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _primaryEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.setInstitutionSecondary,
                      subtitle: context.l10n.setInstitutionSecondarySubtitle,
                      value: _secondaryEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _secondaryEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.setInstitutionALevel,
                      subtitle: context.l10n.setInstitutionALevelSubtitle,
                      value: _aLevelEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _aLevelEnabled = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: RoleWorkflowKit.pick(school, ['name'], fallback: context.l10n.soSchool),
                subtitle: RoleWorkflowKit.pick(school, ['structureTypeLabel', 'structureType']),
                child: Column(
                  children: [
                    _StructureToggle(
                      title: context.l10n.navBoarding,
                      subtitle: context.l10n.soBoardingSubtitle,
                      value: _boardingEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _boardingEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.navTransport,
                      subtitle: context.l10n.soTransportSubtitle,
                      value: _transportEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _transportEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.navHealth,
                      subtitle: context.l10n.soHealthSubtitle,
                      value: _healthEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _healthEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.navDiscipline,
                      subtitle: context.l10n.soDisciplineSubtitle,
                      value: _disciplineEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _disciplineEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.soLibrary,
                      subtitle: context.l10n.soLibrarySubtitle,
                      value: _libraryEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _libraryEnabled = v),
                    ),
                    _StructureToggle(
                      title: context.l10n.soSecurity,
                      subtitle: context.l10n.soSecuritySubtitle,
                      value: _securityEnabled,
                      onChanged: _submitting ? null : (v) => setState(() => _securityEnabled = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _submitting ? null : _save,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_submitting ? context.l10n.soSaving : context.l10n.soSaveStructure),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StructureToggle extends StatelessWidget {
  const _StructureToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}
