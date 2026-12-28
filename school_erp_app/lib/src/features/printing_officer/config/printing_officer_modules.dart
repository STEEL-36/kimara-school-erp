import 'package:flutter/material.dart';

class PrintingOfficerModule {
  const PrintingOfficerModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class PrintingOfficerModules {
  static const all = [
    PrintingOfficerModule(id: 'queue', title: 'Print queue', subtitle: 'Complete or fail approved jobs', icon: Icons.print_outlined, route: '/printing-officer/queue'),
    PrintingOfficerModule(id: 'printers', title: 'Printers', subtitle: 'Status, toner & paper levels', icon: Icons.devices_outlined, route: '/printing-officer/printers'),
    PrintingOfficerModule(id: 'inventory', title: 'Inventory', subtitle: 'Paper, toner & supplies stock', icon: Icons.inventory_2_outlined, route: '/printing-officer/inventory'),
    PrintingOfficerModule(id: 'scanning', title: 'Scan archive', subtitle: 'Archive scanned documents', icon: Icons.document_scanner_outlined, route: '/printing-officer/scanning'),
    PrintingOfficerModule(id: 'logs', title: 'Print logs', subtitle: 'Completed print history', icon: Icons.history_outlined, route: '/printing-officer/logs'),
    PrintingOfficerModule(id: 'reports', title: 'Print reports', subtitle: 'Jobs, logs & scan summary', icon: Icons.assessment_outlined, route: '/printing-officer/reports'),
  ];
}
