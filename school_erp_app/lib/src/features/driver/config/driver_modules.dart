import 'package:flutter/material.dart';

class DriverModule {
  const DriverModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class DriverModules {
  static const all = [
    DriverModule(id: 'vehicle', title: 'Assigned vehicle', subtitle: 'Plate, model, capacity & compliance', icon: Icons.directions_bus_outlined, route: '/driver/vehicle'),
    DriverModule(id: 'route', title: 'Assigned route', subtitle: 'Pickup/drop-off points & schedule', icon: Icons.route_outlined, route: '/driver/route'),
    DriverModule(id: 'inspection', title: 'Daily inspection', subtitle: 'Pre-trip vehicle checklist', icon: Icons.fact_check_outlined, route: '/driver/inspection'),
    DriverModule(id: 'passengers', title: 'Passenger list', subtitle: 'Verify students at pickup & drop-off', icon: Icons.groups_outlined, route: '/driver/passengers'),
    DriverModule(id: 'trip', title: 'Trip management', subtitle: 'Start/end trip & attendance', icon: Icons.play_circle_outline, route: '/driver/trip'),
    DriverModule(id: 'fuel', title: 'Fuel recording', subtitle: 'Submit fuel quantity & cost', icon: Icons.local_gas_station_outlined, route: '/driver/fuel'),
    DriverModule(id: 'incidents', title: 'Incident reporting', subtitle: 'Accidents, delays & safety issues', icon: Icons.report_problem_outlined, route: '/driver/incidents'),
    DriverModule(id: 'maintenance', title: 'Maintenance requests', subtitle: 'Report vehicle problems', icon: Icons.build_outlined, route: '/driver/maintenance'),
    DriverModule(id: 'messages', title: 'Messages', subtitle: 'Notices from transport office', icon: Icons.mail_outline, route: '/driver/messages'),
    DriverModule(id: 'reports', title: 'My reports', subtitle: 'Trip, fuel & incident history', icon: Icons.assessment_outlined, route: '/driver/reports'),
  ];
}
