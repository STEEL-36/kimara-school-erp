import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/head_chef_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/head_chef/data/head_chef_repository.dart';
import 'package:school_erp_app/src/features/head_chef/providers/head_chef_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';

class HeadChefMealPlansPage extends ConsumerWidget {
  const HeadChefMealPlansPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'meal-plans'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'meal-plans'),
      itemsAsync: ref.watch(headChefMealPlansProvider),
      onRetry: () => ref.invalidate(headChefMealPlansProvider),
      emptyIcon: Icons.calendar_month_outlined,
      createLabel: l10n.hcAddMealPlan,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => '${RoleWorkflowKit.pick(i, ['mealType', 'name'])} · ${RoleWorkflowKit.pick(i, ['mealDate', 'date'])}',
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['expectedStudents', 'servings'])} expected · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcMealPlanDialog, fields: [
      ('mealDate', l10n.hcFieldMealDate),
      ('mealType', l10n.hcFieldMealType),
      ('menuItems', l10n.hcFieldMenuItems),
      ('expectedStudents', l10n.hcFieldExpectedStudents),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).createMealPlan({
      ...form,
      'menuItems': form['menuItems']!.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'expectedStudents': int.tryParse(form['expectedStudents'] ?? '') ?? 0,
      'status': 'SCHEDULED',
      'mealDate': form['mealDate']!.isNotEmpty ? form['mealDate'] : DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(headChefMealPlansProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcMealPlanCreated);
  }
}

class HeadChefMenusPage extends ConsumerWidget {
  const HeadChefMenusPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'menus'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'menus'),
      itemsAsync: ref.watch(headChefMenusProvider),
      onRetry: () => ref.invalidate(headChefMenusProvider),
      emptyIcon: Icons.menu_book_outlined,
      createLabel: l10n.hcAddMenu,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['name', 'title']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['mealCategory', 'category'])} · ${RoleWorkflowKit.pick(i, ['nutritionalInfo', 'nutrition'])}',
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcKitchenMenuDialog, fields: [
      ('name', l10n.hcFieldMenuName),
      ('mealCategory', l10n.hcFieldMealCategory),
      ('ingredients', l10n.hcFieldIngredients),
      ('nutritionalInfo', l10n.hcFieldNutritionalInfo),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).createMenu({
      ...form,
      'ingredients': form['ingredients']!.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    });
    ref.invalidate(headChefMenusProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcMenuCreated);
  }
}

class HeadChefMealAllocationPage extends ConsumerWidget {
  const HeadChefMealAllocationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: localizedHeadChefModuleTitle(l10n, 'allocation'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'allocation'),
      dataAsync: ref.watch(headChefMealAllocationProvider),
      onRetry: () => ref.invalidate(headChefMealAllocationProvider),
      onRefresh: () => ref.invalidate(headChefMealAllocationProvider),
      emptyIcon: Icons.people_outline,
      kpiKeys: [
        (l10n.hcKpiBoardingStudents, 'boardingStudents'),
        (l10n.hcKpiDayScholars, 'dayScholarsEligible'),
        (l10n.hcKpiStaffMeals, 'staffMeals'),
        (l10n.hcKpiExpectedToday, 'expectedMealsToday'),
        (l10n.hcKpiServedToday, 'mealsServedToday'),
      ],
    );
  }
}

class HeadChefSpecialDietsPage extends ConsumerWidget {
  const HeadChefSpecialDietsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'diets'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'diets'),
      itemsAsync: ref.watch(headChefSpecialDietsProvider),
      onRetry: () => ref.invalidate(headChefSpecialDietsProvider),
      emptyIcon: Icons.no_food_outlined,
      createLabel: l10n.hcAddDietRecord,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['dietType', 'type'])} · ${RoleWorkflowKit.pick(i, ['restrictions', 'notes'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcSpecialDietDialog, fields: [
      ('studentName', l10n.studentNameLabel),
      ('classLabel', l10n.hcFieldClass),
      ('dietType', l10n.hcFieldDietType),
      ('restrictions', l10n.hcFieldRestrictions),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).createSpecialDiet({...form, 'status': 'ACTIVE'});
    ref.invalidate(headChefSpecialDietsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcSpecialDietRecorded);
  }
}

class HeadChefInventoryPage extends ConsumerWidget {
  const HeadChefInventoryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'inventory'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'inventory'),
      itemsAsync: ref.watch(headChefInventoryProvider),
      onRetry: () => ref.invalidate(headChefInventoryProvider),
      emptyIcon: Icons.inventory_2_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['itemName', 'name', 'item']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['currentQuantity', 'quantity'])} ${RoleWorkflowKit.pick(i, ['unit'])} · ${RoleWorkflowKit.pick(i, ['status'])} · Exp: ${RoleWorkflowKit.pick(i, ['expiryDate'])}',
    );
  }
}

class HeadChefStockRequestsPage extends ConsumerWidget {
  const HeadChefStockRequestsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'stock'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'stock'),
      itemsAsync: ref.watch(headChefStockRequestsProvider),
      onRetry: () => ref.invalidate(headChefStockRequestsProvider),
      emptyIcon: Icons.shopping_cart_outlined,
      createLabel: l10n.hcRequestStock,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['item', 'itemName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['quantity'])} ${RoleWorkflowKit.pick(i, ['unit'])} · ${RoleWorkflowKit.pick(i, ['reason'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcStockRequestDialog, fields: [
      ('item', l10n.hcFieldItem),
      ('quantity', l10n.hcFieldQuantity),
      ('unit', l10n.hcFieldUnit),
      ('reason', l10n.hcFieldReason),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).createStockRequest({
      ...form,
      'quantity': double.tryParse(form['quantity'] ?? '') ?? 0,
      'status': 'PENDING',
      'requestDate': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(headChefStockRequestsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcStockRequestSubmitted);
  }
}

class HeadChefStaffPage extends ConsumerWidget {
  const HeadChefStaffPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'staff'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'staff'),
      itemsAsync: ref.watch(headChefStaffProvider),
      onRetry: () => ref.invalidate(headChefStaffProvider),
      emptyIcon: Icons.groups_outlined,
      createLabel: l10n.hcAssignDuty,
      onCreate: () => _assign(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['fullName', 'name', 'staffName']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['role'])} · ${RoleWorkflowKit.pick(i, ['shift'])} · ${RoleWorkflowKit.pick(i, ['duty', 'task'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcAssignDuty, fields: [
      ('fullName', l10n.hcFieldStaffName),
      ('role', l10n.hcFieldRole),
      ('shift', l10n.hcFieldShift),
      ('duty', l10n.hcFieldDutyTask),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).assignDuty({...form, 'status': 'ON_DUTY'});
    ref.invalidate(headChefStaffProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcDutyAssigned);
  }
}

class HeadChefPreparationPage extends ConsumerWidget {
  const HeadChefPreparationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'preparation'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'preparation'),
      itemsAsync: ref.watch(headChefPreparationProvider),
      onRetry: () => ref.invalidate(headChefPreparationProvider),
      emptyIcon: Icons.soup_kitchen_outlined,
      createLabel: l10n.hcRecordPrep,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['mealType', 'name']),
      itemSubtitle: (i) => 'Prep: ${RoleWorkflowKit.pick(i, ['preparationTime', 'prepTime'])} · Serve: ${RoleWorkflowKit.pick(i, ['servingTime'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcFoodPreparationDialog, fields: [
      ('mealType', l10n.hcFieldMealType),
      ('menuItems', l10n.hcFieldMenuItems),
      ('preparationTime', l10n.hcFieldPreparationTime),
      ('servingTime', l10n.hcFieldServingTime),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).recordPreparation({
      ...form,
      'menuItems': form['menuItems']!.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'status': 'IN_PROGRESS',
    });
    ref.invalidate(headChefPreparationProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcPreparationRecorded);
  }
}

class HeadChefHygienePage extends ConsumerWidget {
  const HeadChefHygienePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'hygiene'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'hygiene'),
      itemsAsync: ref.watch(headChefHygieneProvider),
      onRetry: () => ref.invalidate(headChefHygieneProvider),
      emptyIcon: Icons.clean_hands_outlined,
      createLabel: l10n.hcRecordInspection,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['inspectionDate', 'date']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['complianceStatus', 'status'])} · Kitchen: ${RoleWorkflowKit.pick(i, ['kitchenCleanliness'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcHygieneInspectionDialog, fields: [
      ('kitchenCleanliness', l10n.hcFieldKitchenCleanliness),
      ('staffHygiene', l10n.hcFieldStaffHygiene),
      ('equipmentCleanliness', l10n.hcFieldEquipmentCleanliness),
      ('storageConditions', l10n.hcFieldStorageConditions),
      ('notes', l10n.notesLabel),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).recordHygiene({
      ...form,
      'inspectionDate': DateTime.now().toIso8601String().split('T').first,
      'complianceStatus': 'COMPLIANT',
    });
    ref.invalidate(headChefHygieneProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcInspectionRecorded);
  }
}

class HeadChefEquipmentPage extends ConsumerWidget {
  const HeadChefEquipmentPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'equipment'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'equipment'),
      itemsAsync: ref.watch(headChefEquipmentProvider),
      onRetry: () => ref.invalidate(headChefEquipmentProvider),
      emptyIcon: Icons.kitchen_outlined,
      createLabel: l10n.hcReportMaintenance,
      onCreate: () => _report(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['name', 'equipmentName']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['equipmentType', 'type'])} · ${RoleWorkflowKit.pick(i, ['status'])} · Last: ${RoleWorkflowKit.pick(i, ['lastMaintenanceDate', 'maintenanceDate'])}',
    );
  }

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcEquipmentMaintenanceDialog, fields: [
      ('name', l10n.hcFieldEquipmentName),
      ('equipmentType', l10n.hcFieldEquipmentType),
      ('status', l10n.hcFieldEquipmentStatus),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).reportMaintenance({
      ...form,
      'lastMaintenanceDate': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(headChefEquipmentProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcMaintenanceReported);
  }
}

class HeadChefMealServicePage extends ConsumerWidget {
  const HeadChefMealServicePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'service'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'service'),
      itemsAsync: ref.watch(headChefMealServiceProvider),
      onRetry: () => ref.invalidate(headChefMealServiceProvider),
      emptyIcon: Icons.restaurant_outlined,
      createLabel: l10n.hcRecordService,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => '${RoleWorkflowKit.pick(i, ['mealType', 'name'])} · ${RoleWorkflowKit.pick(i, ['serviceDate', 'date'])}',
      itemSubtitle: (i) => 'Prepared: ${RoleWorkflowKit.pick(i, ['mealsPrepared'])} · Served: ${RoleWorkflowKit.pick(i, ['mealsServed'])} · Leftovers: ${RoleWorkflowKit.pick(i, ['leftoverQuantity', 'leftovers'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcMealServiceDialog, fields: [
      ('mealType', l10n.hcFieldMealType),
      ('mealsPrepared', l10n.hcFieldMealsPrepared),
      ('mealsServed', l10n.hcFieldMealsServed),
      ('leftoverQuantity', l10n.hcFieldLeftoverQuantity),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).recordMealService({
      ...form,
      'mealsPrepared': int.tryParse(form['mealsPrepared'] ?? '') ?? 0,
      'mealsServed': int.tryParse(form['mealsServed'] ?? '') ?? 0,
      'leftoverQuantity': double.tryParse(form['leftoverQuantity'] ?? '') ?? 0,
      'serviceDate': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(headChefMealServiceProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcMealServiceRecorded);
  }
}

class HeadChefWastagePage extends ConsumerWidget {
  const HeadChefWastagePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'wastage'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'wastage'),
      itemsAsync: ref.watch(headChefWastageProvider),
      onRetry: () => ref.invalidate(headChefWastageProvider),
      emptyIcon: Icons.delete_outline,
      createLabel: l10n.hcRecordWastage,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['itemName', 'name', 'wastageType']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['quantity'])} ${RoleWorkflowKit.pick(i, ['unit'])} · ${RoleWorkflowKit.pick(i, ['reason'])} · ${RoleWorkflowKit.pick(i, ['recordDate', 'date'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.hcFoodWastageDialog, fields: [
      ('wastageType', l10n.hcFieldWastageType),
      ('itemName', l10n.hcFieldItemName),
      ('quantity', l10n.hcFieldQuantity),
      ('unit', l10n.hcFieldUnit),
      ('reason', l10n.hcFieldReason),
    ]);
    if (form == null) return;
    await ref.read(headChefRepositoryProvider).recordWastage({
      ...form,
      'quantity': double.tryParse(form['quantity'] ?? '') ?? 0,
      'recordDate': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(headChefWastageProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.hcWastageRecorded);
  }
}

class HeadChefCommunicationsPage extends ConsumerWidget {
  const HeadChefCommunicationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedHeadChefModuleTitle(l10n, 'comms'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'comms'),
      itemsAsync: ref.watch(headChefCommunicationsProvider),
      onRetry: () => ref.invalidate(headChefCommunicationsProvider),
      emptyIcon: Icons.campaign_outlined,
      createLabel: l10n.hcSendMessage,
      onCreate: () => _send(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'title']),
      itemSubtitle: (i) => 'To: ${RoleWorkflowKit.pick(i, ['recipient', 'to'])} · ${RoleWorkflowKit.pick(i, ['message'])} · ${RoleWorkflowKit.pick(i, ['sentDate', 'date'])}',
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sent = await showCommunicationSendDialog(
      context,
      title: l10n.hcKitchenCommunicationDialog,
      onSent: () => ref.invalidate(headChefCommunicationsProvider),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, l10n.hcMessageSent);
  }
}

class HeadChefReportsPage extends ConsumerWidget {
  const HeadChefReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: localizedHeadChefModuleTitle(l10n, 'reports'),
      subtitle: localizedHeadChefModuleSubtitle(l10n, 'reports'),
      dataAsync: ref.watch(headChefReportsProvider),
      onRetry: () => ref.invalidate(headChefReportsProvider),
      onRefresh: () => ref.invalidate(headChefReportsProvider),
      emptyIcon: Icons.assessment_outlined,
    );
  }
}
