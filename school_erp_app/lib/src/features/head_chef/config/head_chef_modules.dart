import 'package:flutter/material.dart';

class HeadChefModule {
  const HeadChefModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class HeadChefModules {
  static const all = [
    HeadChefModule(id: 'meal-plans', title: 'Meal planning', subtitle: 'Weekly breakfast, lunch & dinner schedules', icon: Icons.calendar_month_outlined, route: '/head-chef/meal-plans'),
    HeadChefModule(id: 'menus', title: 'Menu management', subtitle: 'Menus, ingredients & nutrition info', icon: Icons.menu_book_outlined, route: '/head-chef/menus'),
    HeadChefModule(id: 'allocation', title: 'Meal allocation', subtitle: 'Boarding, day scholars & staff meals', icon: Icons.people_outline, route: '/head-chef/meal-allocation'),
    HeadChefModule(id: 'diets', title: 'Special diets', subtitle: 'Medical, allergy & religious requirements', icon: Icons.no_food_outlined, route: '/head-chef/special-diets'),
    HeadChefModule(id: 'inventory', title: 'Kitchen inventory', subtitle: 'Stock levels, usage & expiry tracking', icon: Icons.inventory_2_outlined, route: '/head-chef/inventory'),
    HeadChefModule(id: 'stock', title: 'Stock requests', subtitle: 'Submit food & supply requests', icon: Icons.shopping_cart_outlined, route: '/head-chef/stock-requests'),
    HeadChefModule(id: 'staff', title: 'Kitchen staff', subtitle: 'Duty schedules & task assignments', icon: Icons.groups_outlined, route: '/head-chef/staff'),
    HeadChefModule(id: 'preparation', title: 'Food preparation', subtitle: 'Prep time, serving & completion status', icon: Icons.soup_kitchen_outlined, route: '/head-chef/preparation'),
    HeadChefModule(id: 'hygiene', title: 'Food safety', subtitle: 'Hygiene inspections & compliance', icon: Icons.clean_hands_outlined, route: '/head-chef/hygiene'),
    HeadChefModule(id: 'equipment', title: 'Equipment', subtitle: 'Stoves, ovens, fridges & maintenance', icon: Icons.kitchen_outlined, route: '/head-chef/equipment'),
    HeadChefModule(id: 'service', title: 'Meal service', subtitle: 'Meals prepared, served & leftovers', icon: Icons.restaurant_outlined, route: '/head-chef/meal-service'),
    HeadChefModule(id: 'wastage', title: 'Wastage', subtitle: 'Food waste, spoilage & overstock losses', icon: Icons.delete_outline, route: '/head-chef/wastage'),
    HeadChefModule(id: 'comms', title: 'Communication', subtitle: 'Storekeeper, procurement & administration', icon: Icons.campaign_outlined, route: '/head-chef/communications'),
    HeadChefModule(id: 'reports', title: 'Kitchen reports', subtitle: 'Meals, inventory, safety & wastage analytics', icon: Icons.assessment_outlined, route: '/head-chef/reports'),
  ];
}
