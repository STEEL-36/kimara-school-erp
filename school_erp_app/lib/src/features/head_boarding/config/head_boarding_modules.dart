import 'package:flutter/material.dart';

class HeadBoardingModule {
  const HeadBoardingModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class HeadBoardingModules {
  static const all = [
    HeadBoardingModule(id: 'hostels', title: 'Hostel management', subtitle: 'Blocks, floors, rooms & bed spaces', icon: Icons.night_shelter_outlined, route: '/head-boarding/hostels'),
    HeadBoardingModule(id: 'allocations', title: 'Room allocation', subtitle: 'Assign hostel, room & bed number', icon: Icons.bed_outlined, route: '/head-boarding/allocations'),
    HeadBoardingModule(id: 'transfers', title: 'Room transfers', subtitle: 'Transfer students & maintain history', icon: Icons.swap_horiz_outlined, route: '/head-boarding/transfers'),
    HeadBoardingModule(id: 'students', title: 'Boarding students', subtitle: 'Profiles, contacts & medical info', icon: Icons.school_outlined, route: '/head-boarding/students'),
    HeadBoardingModule(id: 'checkin', title: 'Check-in / check-out', subtitle: 'Term arrival, departure & return', icon: Icons.login_outlined, route: '/head-boarding/check-in-out'),
    HeadBoardingModule(id: 'attendance', title: 'Hostel attendance', subtitle: 'Morning, evening & night roll call', icon: Icons.fact_check_outlined, route: '/head-boarding/attendance'),
    HeadBoardingModule(id: 'leave', title: 'Leave management', subtitle: 'Approve weekend, medical & emergency leave', icon: Icons.event_available_outlined, route: '/head-boarding/leave'),
    HeadBoardingModule(id: 'welfare', title: 'Welfare records', subtitle: 'Counseling, complaints & follow-ups', icon: Icons.favorite_outline, route: '/head-boarding/welfare'),
    HeadBoardingModule(id: 'health', title: 'Health monitoring', subtitle: 'Sick bay, alerts & chronic conditions', icon: Icons.local_hospital_outlined, route: '/head-boarding/health'),
    HeadBoardingModule(id: 'discipline', title: 'Discipline', subtitle: 'Incidents, warnings & follow-up', icon: Icons.gavel_outlined, route: '/head-boarding/discipline'),
    HeadBoardingModule(id: 'visitors', title: 'Visitor management', subtitle: 'Register & approve parent visits', icon: Icons.people_outline, route: '/head-boarding/visitors'),
    HeadBoardingModule(id: 'maintenance', title: 'Hostel maintenance', subtitle: 'Report & track facility issues', icon: Icons.build_outlined, route: '/head-boarding/maintenance'),
    HeadBoardingModule(id: 'lostfound', title: 'Lost & found', subtitle: 'Lost, found & returned items', icon: Icons.search_outlined, route: '/head-boarding/lost-found'),
    HeadBoardingModule(id: 'communication', title: 'Communication', subtitle: 'Notify parents, students & staff', icon: Icons.campaign_outlined, route: '/head-boarding/communication'),
    HeadBoardingModule(id: 'reports', title: 'Hostel reports', subtitle: 'Occupancy, attendance & welfare analytics', icon: Icons.assessment_outlined, route: '/head-boarding/reports'),
    HeadBoardingModule(id: 'pending', title: 'Pending admissions', subtitle: 'Accept boarding students & assign dormitory', icon: Icons.how_to_reg_outlined, route: '/head-boarding/pending-admissions'),
  ];
}
