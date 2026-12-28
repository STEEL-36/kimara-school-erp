import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/onboarding_step_l10n.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Guided pilot onboarding — links to existing modules only (no duplicate APIs).
class SchoolOnboardingWizardPage extends StatefulWidget {
  const SchoolOnboardingWizardPage({super.key});

  @override
  State<SchoolOnboardingWizardPage> createState() => _SchoolOnboardingWizardPageState();
}

class _SchoolOnboardingWizardPageState extends State<SchoolOnboardingWizardPage> {
  var _step = 0;
  final _completed = <int>{};

  static const _steps = [
    _WizardStep('profile', '/school-admin', Icons.apartment_outlined),
    _WizardStep('branding', '/settings', Icons.palette_outlined),
    _WizardStep('academic_year', '/academics/academic-year', Icons.calendar_month_outlined),
    _WizardStep('classes', '/academics/classes', Icons.class_outlined),
    _WizardStep('staff', '/school-admin/staff-accounts', Icons.groups_outlined),
    _WizardStep('parents', '/import', Icons.family_restroom_outlined),
    _WizardStep('students', '/students/batch', Icons.school_outlined),
    _WizardStep('fees', '/finance/categories', Icons.payments_outlined),
    _WizardStep('verification', '/audit', Icons.verified_outlined),
    _WizardStep('go_live', '/executive', Icons.rocket_launch_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = _steps[_step];
    final progress = _completed.length / _steps.length;
    final stepTitle = localizedOnboardingStepTitle(l10n, current.id);

    return ErpPageScaffold(
      title: l10n.onbWizardTitle,
      subtitle: l10n.onbWizardSubtitle(_step + 1, _steps.length, (progress * 100).round()),
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: progress),
          const SizedBox(height: AppSpacing.xl),
          ErpSectionCard(
            title: stepTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(current.icon, size: 32),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(localizedOnboardingStepDescription(l10n, current.id), style: Theme.of(context).textTheme.bodyLarge)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.go(current.route),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.onbOpenStep(stepTitle)),
                ),
                const SizedBox(height: AppSpacing.md),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.onbMarkComplete),
                  value: _completed.contains(_step),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _completed.add(_step);
                    } else {
                      _completed.remove(_step);
                    }
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              OutlinedButton(
                onPressed: _step > 0 ? () => setState(() => _step--) : null,
                child: Text(l10n.onbPrevious),
              ),
              const Spacer(),
              if (_step < _steps.length - 1)
                FilledButton(
                  onPressed: () => setState(() => _step++),
                  child: Text(l10n.onbNextStep),
                )
              else
                FilledButton.icon(
                  onPressed: _completed.length == _steps.length ? () => context.go('/executive') : null,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(l10n.onbFinish),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.onbAllSteps, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _steps.length; i++)
                FilterChip(
                  label: Text('${i + 1}. ${localizedOnboardingStepTitle(l10n, _steps[i].id)}'),
                  selected: _step == i,
                  avatar: _completed.contains(i) ? const Icon(Icons.check, size: 16) : null,
                  onSelected: (_) => setState(() => _step = i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WizardStep {
  const _WizardStep(this.id, this.route, this.icon);
  final String id;
  final String route;
  final IconData icon;
}
