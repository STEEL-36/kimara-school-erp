import 'package:flutter/material.dart';

class FinanceModule {
  const FinanceModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class FinanceModules {
  static const all = [
    FinanceModule(
      id: 'operations',
      title: 'Accounting control center',
      subtitle: 'Cashier, procurement, 3-way match, vouchers & reconciliations',
      icon: Icons.verified_user_outlined,
      route: '/finance/operations',
    ),
    FinanceModule(
      id: 'pending',
      title: 'Pending fee assignment',
      subtitle: 'Accept students & assign tuition installments',
      icon: Icons.how_to_reg_outlined,
      route: '/finance/pending-admissions',
    ),
    FinanceModule(
      id: 'invoices',
      title: 'Fee collection',
      subtitle: 'Invoices and outstanding balances',
      icon: Icons.payments_outlined,
      route: '/finance/invoices',
    ),
    FinanceModule(
      id: 'payments',
      title: 'Record payment',
      subtitle: 'Cash, mobile money, bank transfer',
      icon: Icons.point_of_sale_outlined,
      route: '/finance/payments',
    ),
    FinanceModule(
      id: 'categories',
      title: 'Fee categories',
      subtitle: 'Tuition, transport, boarding structures',
      icon: Icons.category_outlined,
      route: '/finance/categories',
    ),
    FinanceModule(
      id: 'statements',
      title: 'Statements, Periods & AR',
      subtitle: 'P&L, Balance Sheet, Cash Flow, AR Aging, Fiscal Periods & EFT CSV',
      icon: Icons.analytics_outlined,
      route: '/finance/statements',
    ),
  ];
}
