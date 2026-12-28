import 'package:flutter/material.dart';

class HeadDriverModule {
  const HeadDriverModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class HeadDriverModules {
  static const all = [
    HeadDriverModule(id: 'vehicles', title: 'Vehicle management', subtitle: 'Fleet status, capacity & licenses', icon: Icons.directions_bus_outlined, route: '/head-driver/vehicles'),
    HeadDriverModule(id: 'maintenance', title: 'Maintenance tracking', subtitle: 'Service history & preventive schedules', icon: Icons.build_outlined, route: '/head-driver/maintenance'),
    HeadDriverModule(id: 'drivers', title: 'Driver management', subtitle: 'Records, assignments & license monitoring', icon: Icons.badge_outlined, route: '/head-driver/drivers'),
    HeadDriverModule(id: 'routes', title: 'Route management', subtitle: 'Pickup/drop-off, capacity & assignments', icon: Icons.route_outlined, route: '/head-driver/routes'),
    HeadDriverModule(id: 'students', title: 'Student transport', subtitle: 'Route assignments & passenger lists', icon: Icons.school_outlined, route: '/head-driver/students'),
    HeadDriverModule(id: 'trips', title: 'Daily operations', subtitle: 'Trips, delays & attendance verification', icon: Icons.today_outlined, route: '/head-driver/trips'),
    HeadDriverModule(id: 'fuel', title: 'Fuel management', subtitle: 'Purchases, consumption & efficiency', icon: Icons.local_gas_station_outlined, route: '/head-driver/fuel'),
    HeadDriverModule(id: 'incidents', title: 'Incident management', subtitle: 'Accidents, breakdowns & delays', icon: Icons.report_problem_outlined, route: '/head-driver/incidents'),
    HeadDriverModule(id: 'compliance', title: 'Safety compliance', subtitle: 'Insurance, licenses & inspections', icon: Icons.verified_user_outlined, route: '/head-driver/compliance'),
    HeadDriverModule(id: 'reports', title: 'Transport reports', subtitle: 'Utilization, fuel & route performance', icon: Icons.assessment_outlined, route: '/head-driver/reports'),
    HeadDriverModule(id: 'communication', title: 'Communication', subtitle: 'Notify drivers, parents & admin', icon: Icons.campaign_outlined, route: '/head-driver/communication'),
    HeadDriverModule(id: 'pending', title: 'Pending admissions', subtitle: 'Accept day scholars & assign bus & route', icon: Icons.how_to_reg_outlined, route: '/transport/pending-admissions'),
  ];
}
