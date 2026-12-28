#!/usr/bin/env python3
"""Generate catalog ARB keys and catalog_label_l10n.dart from catalog definitions."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "lib"

# --- Fedena areas (from fedena_submodule_config.dart) ---
FEDENA_AREAS = [
    ("finance", "Finance", "Fees, invoices, collections, and receipts", "/finance"),
    ("academics", "Academics", "Classes, subjects, timetable, attendance, and exams", "/academics"),
    ("students", "Students", "Admissions, directory, and student records", "/students"),
    ("system_owner", "System owner", "Institution configuration and platform health", "/system-owner"),
    ("boarding", "Boarding", "Hostels, rooms, and allocations", "/boarding"),
    ("health", "Health", "Clinic and medical records", "/health"),
    ("security", "Security", "Gate passes and visitors", "/security"),
    ("transport", "Transport", "Fleet and routes", "/transport"),
    ("kitchen", "Kitchen", "Meals and inventory", "/kitchen"),
    ("discipline", "Discipline", "Conduct and incidents", "/discipline"),
    ("parents", "Parents", "Guardians and family links", "/parents"),
    ("hr", "Human resources", "Employees, payroll, leave, and attendance", "/hr"),
    ("workflow", "Workflow", "Approvals and requests", "/workflow"),
]

FEDENA_SUBS = [
    ("/finance/pending-admissions", "Pending fee assignment", "Accept students & assign installments"),
    ("/finance/invoices", "Fee collection", "Invoices and outstanding balances"),
    ("/finance/payments", "Record payment", "Cash, mobile money, bank transfer"),
    ("/finance/categories", "Fee categories", "Tuition, transport, boarding fees"),
    ("/finance/scholarships", "Scholarships & waivers", "Discounts applied during billing"),
    ("/finance/billing-runs", "Billing runs", "Generate term invoices"),
    ("/finance/journal", "General ledger", "Posted journal entries"),
    ("/finance/chart-of-accounts", "Chart of accounts", "Ledger account codes"),
    ("/reports", "Fee reports", "Collection and defaulter reports"),
    ("/academics/pending-admissions", "Pending admissions", "Accept students and assign class & stream"),
    ("/academics/students", "Student academic management", "Profiles, placement, transfers, report cards"),
    ("/academics/academic-year", "Academic year & terms", "Years, terms, open/close/lock"),
    ("/academics/classes", "Classes", "Sections and class teachers"),
    ("/academics/curriculum", "Curriculum & subjects", "Subjects, categories, compulsory/elective"),
    ("/academics/subjects", "Subjects catalog", "Subject centre and allocations"),
    ("/academics/teachers", "Teacher allocation", "Subject-class assignment & syllabus"),
    ("/academics/timetable-builder", "Timetable builder", "Class, teacher & room timetables"),
    ("/academics/timetable", "Timetable catalog", "Published period schedules"),
    ("/academics/examinations", "Examination management", "Setup, scheduling, invigilation"),
    ("/academics/exams", "Exams catalog", "Scheduled examinations list"),
    ("/academics/marks", "Marks & approval", "Teacher → HOD → Academic Master"),
    ("/academics/grading", "Grading schemes", "A–F scales, national schemes"),
    ("/academics/results", "Result processing", "Rankings, GPA, divisions"),
    ("/academics/report-cards", "Report cards", "Generate & publish PDF/Excel"),
    ("/academics/promotions", "Promotion management", "Automatic & manual promotion rules"),
    ("/academics/alumni", "Alumni & graduates", "Graduated students and academic history"),
    ("/academics/attendance/register", "Attendance register", "Daily roll call — mark P / A / L"),
    ("/academics/attendance", "Attendance report", "Class-wise attendance summary"),
    ("/academics/analytics", "Academic analytics", "Performance dashboards"),
    ("/academics/communications", "Academic communications", "SMS, email, app, parent portal"),
    ("/students/directory", "Student directory", "Search and open student 360°"),
    ("/students/admit", "Admission", "New student registration"),
    ("/students/batch", "Batch registration", "Excel template upload for bulk admission"),
    ("/system-owner/analytics", "Platform analytics", "Multi-school KPIs and breakdown"),
    ("/system-owner/dashboard", "Platform dashboard", "System owner control center"),
    ("/settings", "Institution settings", "Branding, modules, and school configuration"),
    ("/boarding/pending-admissions", "Pending admissions (head matron)", "Accept boarding students and assign dormitory"),
    ("/boarding-guardian/pending-admissions", "Pending bed assignments", "Dormitory matron assigns room and bed"),
    ("/boarding/dormitories", "Dormitories", "Capacity and occupancy"),
    ("/boarding/allocations", "Room allocation", "Assign beds to students"),
    ("/health/records", "Medical records", "Allergies and chronic conditions"),
    ("/health/visits", "Clinic visits", "Today's visits and outcomes"),
    ("/security/gate-passes", "Gate passes", "Student exit permissions"),
    ("/security/visitors", "Visitors", "Check-in and check-out"),
    ("/transport/pending-admissions", "Pending admissions", "Head driver: assign bus, driver & route"),
    ("/transport/vehicles", "Vehicles", "Buses and drivers"),
    ("/transport/routes", "Routes", "Stops and student lists"),
    ("/kitchen/meals", "Meal schedule", "Daily menus"),
    ("/kitchen/inventory", "Inventory", "Stock and reorder levels"),
    ("/discipline/cases", "Discipline cases", "Open and closed incidents"),
    ("/parents/directory", "Parent directory", "Guardian accounts"),
    ("/hr/employees", "Employees", "Staff records and profiles"),
    ("/hr/payroll", "Payroll", "Salary runs and payslips"),
    ("/hr/leave", "Leave", "Applications and approvals"),
    ("/hr/attendance", "Attendance", "Daily staff attendance"),
    ("/hr/performance", "Performance", "Reviews and appraisals"),
    ("/hr/disciplinary", "Disciplinary", "Staff conduct records"),
    ("/hr/training", "Training", "Courses and certifications"),
    ("/hr/self-service", "Self service", "Payslips and leave balances"),
    ("/hr/reports", "Reports", "HR analytics and exports"),
    ("/workflow/systems", "Systems & workflows", "Modules, pipelines, and role responsibilities"),
    ("/workflow/requests", "My requests", "Pending and completed"),
    ("/workflow/analytics", "Analytics", "SLA and throughput"),
    ("/workflow/policy-settings", "Policy settings", "Approval chains"),
]

WF_SYSTEMS = [
    ("/students", "Students", "Admission, directory, student 360°"),
    ("/academics", "Academics", "Classes, timetable, exams, attendance"),
    ("/finance", "Finance", "Fees, invoices, payments, reports"),
    ("/hr", "Human resources", "Employees, payroll, leave, attendance"),
    ("/transport", "Transport", "Fleet, routes, student assignments"),
    ("/boarding", "Boarding", "Dormitories, rooms, bed allocation"),
    ("/health", "Health", "Clinic visits and medical records"),
    ("/security", "Security", "Gate passes and visitors"),
    ("/parents", "Parents", "Guardian accounts and portal"),
    ("/discipline", "Discipline", "Conduct cases and incidents"),
    ("/kitchen", "Kitchen", "Meals and inventory"),
    ("/workflow", "Workflow", "Approvals, requests, policy chains"),
    ("/school-admin", "School administration", "Staff accounts, monitoring, settings"),
]

WF_PIPELINES = [
    ("student_admission", "Student admission", "From registration to fully active enrolment", [
        (1, "Register student", "Complete Tanzania admission form — identity, parents, documents, health & transport.", "Registry / Administration"),
        (2, "Admission confirmation", "Interactive summary and downloadable PDF for parents and school records.", "Registry"),
        (3, "Academic approval", "Assign or confirm class and stream — required before transport, boarding, or fees.", "Academic office"),
        (4, "Transport assignment", "Head driver assigns bus, driver, route, and pickup point for day scholars.", "Head driver", True),
        (5, "Boarding — dormitory", "Head matron accepts boarding students and assigns a dormitory.", "Head matron", True),
        (6, "Boarding — room & bed", "Dormitory matron assigns room and bed within the dormitory.", "Dormitory matron", True),
        (7, "Fee assignment", "Accounts assigns tuition installments and other charges.", "Accounts / Finance"),
        (8, "Student active", "Student status becomes ACTIVE — full access to academics, finance, and portals.", "All departments"),
    ]),
    ("employee_enrollment", "Employee enrollment", "From HR registration to onboarded staff member", [
        (1, "Create employee record", "Basic info, employment, payroll, academic (teachers), medical, and document uploads.", "HR staff"),
        (2, "Enrollment confirmation", "Interactive onboarding packet and downloadable PDF.", "HR staff"),
        (3, "Teaching qualifications", "Add subject qualifications and teaching licence for teaching staff.", "HR / Academic", True),
        (4, "System account", "Administrator creates login, assigns role, and links to employee profile.", "School administrator"),
        (5, "Payroll setup", "Confirm bank details, statutory numbers, and salary for payroll runs.", "HR / Finance"),
        (6, "Induction complete", "Employee is active — attendance, leave, and self-service available.", "Department head"),
    ]),
    ("student_leave", "Student leave & gate pass", "Parent request through clearance to exit", [
        (1, "Leave request", "Parent or guardian submits leave request via portal or class teacher.", "Parent / Class teacher"),
        (2, "Class teacher review", "Class teacher confirms attendance impact and forwards request.", "Class teacher"),
        (3, "Approval chain", "Headmaster, boarding, health, or security review depending on leave type.", "Approvers"),
        (4, "Gate pass issued", "Security issues gate pass for student exit and return.", "Security"),
    ]),
    ("hr_leave", "Staff leave", "Employee leave request and approval", [
        (1, "Request leave", "Employee submits annual, sick, maternity, or other leave with dates and reason.", "Employee / HR"),
        (2, "HR review", "HR verifies balance, coverage, and forwards to headmaster if required.", "HR staff"),
        (3, "Headmaster approval", "Final approval for extended or sensitive leave types.", "Headmaster"),
        (4, "Leave recorded", "Approved leave updates balances and attendance expectations.", "HR"),
    ]),
    ("marks_results", "Marks & report cards", "From teacher entry to published results", [
        (1, "Enter marks", "Subject teachers record continuous assessment and exam scores.", "Subject teacher"),
        (2, "HOD approval", "Head of department reviews and approves class marks.", "Head of department"),
        (3, "Result processing", "Academic master computes rankings, GPA, and divisions.", "Academic master"),
        (4, "Generate report cards", "Academic office generates draft report cards from approved results.", "Academic office"),
        (5, "Headmaster approval", "Headmaster reviews and approves — report cards are then released to parents automatically.", "Headmaster"),
    ]),
    ("fee_collection", "Fee collection", "Assign charges, invoice, and collect payment", [
        (1, "Fee assignment", "Assign fee structure during admission or at term start.", "Accounts"),
        (2, "Invoices", "Generate invoices and track outstanding balances per student.", "Accounts"),
        (3, "Record payment", "Collect cash, mobile money, or bank transfer and issue receipt.", "Cashier / Accounts"),
        (4, "Reports", "Collection summaries, defaulters, and financial reports.", "Finance / Director"),
    ]),
    ("approvals_hub", "Central approvals", "All pending workflow requests in one place", [
        (1, "My requests", "View requests you submitted and their current stage.", "Any staff"),
        (2, "Act on pending items", "Approve, reject, or forward items assigned to your role.", "Approvers"),
        (3, "Workflow analytics", "SLA, throughput, and backlog monitoring.", "Administration"),
        (4, "Policy settings", "Configure approval chains per school structure.", "School administrator"),
    ]),
]

ROLE_GROUPS = [
    ("leadership_executive", "Leadership & executive"),
    ("academic_teaching", "Academic & teaching"),
    ("student_family", "Student & family services"),
    ("finance_hr", "Finance & human resources"),
    ("transport_boarding", "Transport & boarding"),
    ("health_security", "Health & security"),
    ("kitchen_support", "Kitchen & support services"),
    ("parents_platform", "Parents & platform"),
]

ROLES = [
    ("super_admin", "Super admin", "Platform owner — manages multiple schools, system configuration, and platform health.", "parents_platform",
     ["System owner", "Settings", "All modules (override)"],
     ["Create schools", "Platform dashboard", "Institution settings", "Module enablement"]),
    ("administration", "School administration", "School-level administrator — full ERP access, staff accounts, monitoring, and configuration.", "parents_platform",
     ["Students", "Academics", "Finance", "HR", "Workflow", "School administration", "Settings", "Automation"],
     ["Staff account provisioning", "School monitoring", "Module configuration", "Data import & onboarding", "Workflow policy settings"]),
    ("school_director", "School / institution director", "Executive oversight — approvals, analytics, department monitoring, strategy, and compliance.", "leadership_executive",
     ["Executive", "Workflow", "Reports", "Communication center", "Audit"],
     ["Approval center", "Executive analytics", "Department monitoring", "Strategic goals", "Risk & compliance", "Admissions oversight"]),
    ("headmaster", "Headmaster", "School leadership with full operational access — leads from headmaster modules and can open any role workspace as support when needed.", "leadership_executive",
     ["Headmaster leadership hub", "All support role workspaces", "Students", "Academics", "Finance", "HR", "Transport", "Boarding", "Health", "Security", "Kitchen", "Discipline", "Workflow", "School settings"],
     ["Leadership dashboard & approvals", "Admissions & student oversight", "Step into any role workspace (support modules)", "Cross-department reports & audit", "Staff accounts & school configuration"]),
    ("academic_master", "Academic master", "Leads teaching & learning — curriculum, exams, marks approval chain, promotions, and admissions.", "academic_teaching",
     ["Academics", "Students (pending admissions)", "Workflow"],
     ["Pending admissions", "Curriculum & subjects", "Timetable & exams", "Marks & result processing", "Report cards & promotions", "Academic analytics", "Leave escalations"]),
    ("academic_staff", "Academic staff (HOD)", "Head of department — reviews and approves class marks before Academic Master publishes results.", "academic_teaching",
     ["Academics"], ["HOD marks approval"]),
    ("class_teacher", "Class teacher", "Owns one class — attendance, welfare, discipline, parent contact, and leave recommendations.", "academic_teaching",
     ["Class teacher workspace", "Student leave", "Discipline", "Academics"],
     ["Class students & attendance", "Leave requests review", "Discipline records", "Parent communication", "Promotion recommendations", "Exam monitoring"]),
    ("subject_teacher", "Subject teacher", "Teaches assigned subjects — marks entry, assessments, lesson planning, and subject attendance.", "academic_teaching",
     ["Subject teacher workspace", "Academics (marks)", "Student leave"],
     ["Marks entry & assessments", "Subject attendance", "Lesson planning & syllabus", "Report card remarks", "Discipline referrals", "Parent notices"]),
    ("school_secretary", "School secretary", "Front office — student/staff records, correspondence, admissions paperwork, and certificates.", "student_family",
     ["Students", "HR (records)", "Parents", "Workflow"],
     ["Student & staff records", "Admissions paperwork", "Correspondence & meetings", "Certificates & documents", "Visitor log"]),
    ("accounts_staff", "Accounts staff", "Finance officer — assigns fees at admission, invoices students, and records payments.", "finance_hr",
     ["Finance", "Students (pending fee assignment)", "Reports"],
     ["Pending fee assignment", "Fee collection & invoices", "Record payments", "Fee categories", "Collection reports"]),
    ("hr_staff", "HR staff", "Human resources — employee enrollment, payroll, leave, attendance, and staff records only.", "finance_hr",
     ["Human resources", "Workflow (staff leave)"],
     ["Employee enrollment", "Payroll runs & payslips", "Leave management", "Attendance records", "Staff documents"]),
    ("head_driver", "Head driver", "Transport manager — fleet, routes, drivers, and assigning day scholars to buses.", "transport_boarding",
     ["Transport", "Students (pending transport admissions)"],
     ["Pending transport admissions", "Vehicle & driver management", "Route planning", "Daily operations", "Fuel & safety compliance"]),
    ("driver", "Driver", "Runs assigned route — daily inspections, passenger lists, trips, and incident reporting.", "transport_boarding",
     ["Driver workspace", "Transport"],
     ["Daily vehicle inspection", "Passenger verification", "Trip management", "Fuel recording", "Incident reporting"]),
    ("head_boarding", "Head matron (head boarding)", "Boarding lead — accepts boarding students, assigns dormitories, and oversees hostel operations.", "transport_boarding",
     ["Boarding", "Students (pending boarding admissions)", "Student leave"],
     ["Pending boarding admissions", "Hostel & room allocation", "Boarding attendance", "Welfare & discipline", "Visitor management"]),
    ("boarding_guardian", "Boarding guardian (matron / patron)", "Dormitory care — assigns beds, roll call, welfare, health monitoring, and room inspections.", "transport_boarding",
     ["Boarding", "Students (pending bed assignment)", "Health"],
     ["Pending bed assignments", "Roll call & welfare", "Health monitoring", "Room inspection", "Leave monitoring"]),
    ("school_doctor", "School doctor", "Clinical lead — diagnoses, sick bay, referrals, medical leave, and health screenings.", "health_security",
     ["Health", "Student leave (medical)", "Workflow"],
     ["Clinic visits & sick bay", "Medical leave approval", "Hospital referrals", "Health screenings", "Sports clearance"]),
    ("school_nurse", "School nurse", "Front-line clinic — visits, first aid, medication, and draft referrals to the doctor.", "health_security",
     ["Health"],
     ["Clinic visits", "Sick bay & first aid", "Medication administration", "Chronic condition monitoring", "Daily medical log"]),
    ("head_security", "Head of security", "Campus security command — personnel, gate passes, access control, incidents, and emergencies.", "health_security",
     ["Security", "Student leave", "Workflow"],
     ["Gate passes", "Visitor & vehicle logs", "Security incidents", "Duty rosters", "Emergency drills"]),
    ("security_guard", "Security guard", "On-duty guard — verifies visitors, controls student exits, patrols, and reports incidents.", "health_security",
     ["Security"],
     ["Visitor management", "Student exit control", "Patrol reporting", "Incident reporting", "Emergency response"]),
    ("discipline_officer", "Discipline officer", "Investigates misconduct — cases, warnings, suspensions, and counseling referrals.", "student_family",
     ["Discipline", "Workflow"],
     ["Discipline cases", "Investigations", "Warnings & suspensions", "Counseling referrals", "Parent communication"]),
    ("head_chef", "Head chef", "Kitchen operations — meal planning, inventory, staff, hygiene, and service.", "kitchen_support",
     ["Kitchen"],
     ["Meal planning & menus", "Kitchen inventory", "Food safety & preparation", "Special diets", "Wastage tracking"]),
    ("printing_officer", "Printing officer", "Print shop — manages queue, printers, inventory, scanning, and print logs.", "kitchen_support",
     ["Printing officer workspace"],
     ["Print queue", "Printer maintenance", "Inventory & scanning", "Print logs & reports"]),
    ("parent", "Parent / guardian", "Parent portal — views child progress, pays fees, requests leave, and receives school notices.", "parents_platform",
     ["Parent portal", "Finance (fees)", "Student leave"],
     ["Student profile & attendance", "Results & report cards", "Fee balances & payments", "Leave requests", "Transport & health updates", "School announcements"]),
]

MODULE_CONFIGS = [
    ("academics", "Academic", "Academics", "Classes, subjects, timetables, attendance, and examinations",
     [("Classes", ["Name", "Stream", "Students", "Class teacher"]),
      ("Subjects", ["Code", "Name", "Level", "Teacher"]),
      ("Timetable", ["Class", "Day", "Period", "Subject", "Room"]),
      ("Attendance", ["Date", "Class", "Present", "Absent", "Late"]),
      ("Exams", ["Name", "Term", "Start", "End", "Status"])]),
    ("boarding", "Residential", "Boarding", "Dormitories, room allocations, and occupancy",
     [("Dormitories", ["Name", "Gender", "Capacity", "Occupied"]),
      ("Allocations", ["Student", "Dormitory", "Room", "Bed", "Status"])]),
    ("health", "Clinic", "Health", "Medical records, clinic visits, and medication tracking",
     [("Medical records", ["Student", "Blood group", "Allergies", "Chronic"]),
      ("Clinic visits", ["Student", "Date", "Complaint", "Outcome"])]),
    ("security", "Campus", "Security", "Gate passes, visitors, and clearance",
     [("Gate passes", ["Student", "Type", "From", "To", "Status"]),
      ("Visitors", ["Name", "Purpose", "Host", "Check-in", "Status"])]),
    ("discipline", "Conduct", "Discipline", "Behavior cases, sanctions, and follow-up",
     [("Cases", ["Student", "Incident", "Date", "Sanction", "Status"])]),
    ("transport", "Fleet", "Transport", "Vehicles, routes, and student pickup",
     [("Vehicles", ["Plate", "Type", "Capacity", "Driver", "Status"]),
      ("Routes", ["Name", "Vehicle", "Stops", "Students"])]),
    ("kitchen", "Catering", "Kitchen", "Meal schedules, dietary needs, and inventory",
     [("Meals", ["Date", "Meal", "Menu", "Notes"]),
      ("Inventory", ["Item", "Quantity", "Unit", "Reorder at"])]),
    ("notifications", "Comms", "Notifications", "In-app, SMS, email, and push delivery",
     [("All", ["Title", "Body", "Channel", "Read", "Created"])]),
    ("parents", "Community", "Parents", "Guardian accounts and student links",
     [("Directory", ["Name", "Email", "Phone", "Children"])]),
]


def route_key(route: str) -> str:
    return re.sub(r"[^a-zA-Z0-9]+", "_", route.strip("/")).strip("_")


def camel_key(parts: list[str]) -> str:
    return "".join(p[:1].upper() + p[1:] for p in parts if p)


def build_entries():
    en = {}
    sw = {}

    for slug, title, subtitle, _ in FEDENA_AREAS:
        en[f"catArea{camel_key([slug, 'title'])}"] = title
        en[f"catArea{camel_key([slug, 'subtitle'])}"] = subtitle
        sw[f"catArea{camel_key([slug, 'title'])}"] = title  # placeholder, filled below

    for route, label, subtitle in FEDENA_SUBS:
        rk = route_key(route)
        en[f"catSub{camel_key([rk, 'label'])}"] = label
        en[f"catSub{camel_key([rk, 'subtitle'])}"] = subtitle

    for route, title, subtitle in WF_SYSTEMS:
        rk = route_key(route)
        en[f"catSys{camel_key([rk, 'title'])}"] = title
        en[f"catSys{camel_key([rk, 'subtitle'])}"] = subtitle

    for pid, title, subtitle, steps in WF_PIPELINES:
        pid_c = camel_key(pid.split("_"))
        en[f"catPipe{camel_key([pid_c, 'title'])}"] = title
        en[f"catPipe{camel_key([pid_c, 'subtitle'])}"] = subtitle
        for step in steps:
            order = step[0]
            en[f"catPipe{camel_key([pid_c, f'step{order}', 'title'])}"] = step[1]
            en[f"catPipe{camel_key([pid_c, f'step{order}', 'desc'])}"] = step[2]
            if len(step) > 3 and isinstance(step[3], str):
                en[f"catPipe{camel_key([pid_c, f'step{order}', 'role'])}"] = step[3]

    for gid, group in ROLE_GROUPS:
        en[f"catRoleGroup{camel_key(gid.split('_'))}"] = group

    for rid, title, summary, gid, mods, tasks in ROLES:
        rc = camel_key(rid.split("_"))
        en[f"catRole{rc}Title"] = title
        en[f"catRole{rc}Summary"] = summary
        for i, m in enumerate(mods, 1):
            en[f"catRole{rc}Mod{i}"] = m
        for i, t in enumerate(tasks, 1):
            en[f"catRole{rc}Task{i}"] = t

    for cfg, eyebrow, title, subtitle, tabs in MODULE_CONFIGS:
        cc = camel_key([cfg])
        en[f"catMod{cc}Eyebrow"] = eyebrow
        en[f"catMod{cc}Title"] = title
        en[f"catMod{cc}Subtitle"] = subtitle
        for tab_label, cols in tabs:
            tl = camel_key([tab_label.replace(" ", "")])
            en[f"catMod{cc}Tab{tl}"] = tab_label
            for col in cols:
                ck = camel_key([col.replace(" ", "")])
                en[f"catMod{cc}Col{tl}{ck}"] = col

    # Swahili translations (curated)
    sw_map = {
        "Finance": "Fedha", "Academics": "Masomo", "Students": "Wanafunzi", "System owner": "Mmiliki wa mfumo",
        "Boarding": "Bweni", "Health": "Afya", "Security": "Usalama", "Transport": "Usafiri", "Kitchen": "Jikoni",
        "Discipline": "Nidhamu", "Parents": "Wazazi", "Human resources": "Rasilimali watu", "Workflow": "Mtiririko wa kazi",
        "Fees, invoices, collections, and receipts": "Ada, ankara, ukusanyaji, na risiti",
        "Classes, subjects, timetable, attendance, and exams": "Madarasa, masomo, ratiba, mahudhurio, na mitihani",
        "Admissions, directory, and student records": "Uandikishaji, orodha, na rekodi za wanafunzi",
        "Institution configuration and platform health": "Usanidi wa taasisi na afya ya jukwaa",
        "Hostels, rooms, and allocations": "Hosteli, vyumba, na mgao",
        "Clinic and medical records": "Kliniki na rekodi za matibabu",
        "Gate passes and visitors": "Vibali vya lango na wageni",
        "Fleet and routes": "Gari na njia",
        "Meals and inventory": "Milo na hesabu ya stoo",
        "Conduct and incidents": "Tabia na matukio",
        "Guardians and family links": "Walezi na uhusiano wa familia",
        "Employees, payroll, leave, and attendance": "Wafanyakazi, mishahara, likizo, na mahudhurio",
        "Approvals and requests": "Idhini na maombi",
        "Leadership & executive": "Uongozi na utendaji",
        "Academic & teaching": "Masomo na ufundishaji",
        "Student & family services": "Huduma za wanafunzi na familia",
        "Finance & human resources": "Fedha na rasilimali watu",
        "Transport & boarding": "Usafiri na bweni",
        "Health & security": "Afya na usalama",
        "Kitchen & support services": "Jikoni na huduma za msaada",
        "Parents & platform": "Wazazi na jukwaa",
    }
    for k, v in en.items():
        sw[k] = sw_map.get(v, v)  # default English; manual pass for critical strings

    return en, sw


def gen_dart(en_keys: dict):
    lines = [
        "import 'package:school_erp_app/l10n/app_localizations.dart';",
        "import 'package:school_erp_app/src/core/l10n/nav_label_l10n.dart';",
        "",
        "String _routeKey(String route) => route.replaceAll(RegExp(r'^/|/$'), '').replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');",
        "",
        "String localizedCatalogLabel(AppLocalizations l10n, String english) {",
        "  final nav = localizedNavLabel(l10n, english);",
        "  if (nav != english) return nav;",
        "  return english;",
        "}",
        "",
        "String localizedFedenaAreaTitle(AppLocalizations l10n, String baseRoute) => switch (baseRoute) {",
    ]
    for slug, title, _, route in FEDENA_AREAS:
        key = f"catArea{camel_key([slug, 'title'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => localizedCatalogLabel(l10n, baseRoute),")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedFedenaAreaSubtitle(AppLocalizations l10n, String baseRoute) => switch (baseRoute) {")
    for slug, _, subtitle, route in FEDENA_AREAS:
        key = f"catArea{camel_key([slug, 'subtitle'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedFedenaSubmoduleLabel(AppLocalizations l10n, String route) => switch (route) {")
    for route, _, _ in FEDENA_SUBS:
        rk = route_key(route)
        key = f"catSub{camel_key([rk, 'label'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => localizedCatalogLabel(l10n, route),")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedFedenaSubmoduleSubtitle(AppLocalizations l10n, String route) => switch (route) {")
    for route, _, subtitle in FEDENA_SUBS:
        rk = route_key(route)
        key = f"catSub{camel_key([rk, 'subtitle'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    # WF systems, pipelines, roles, module configs - similar switches
    lines.append("")
    lines.append("String localizedWfSystemTitle(AppLocalizations l10n, String hubRoute) => switch (hubRoute) {")
    for route, title, _ in WF_SYSTEMS:
        rk = route_key(route)
        key = f"catSys{camel_key([rk, 'title'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => localizedCatalogLabel(l10n, hubRoute),")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfSystemSubtitle(AppLocalizations l10n, String hubRoute) => switch (hubRoute) {")
    for route, _, subtitle in WF_SYSTEMS:
        rk = route_key(route)
        key = f"catSys{camel_key([rk, 'subtitle'])}"
        lines.append(f"    '{route}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfPipelineTitle(AppLocalizations l10n, String id) => switch (id) {")
    for pid, title, _, _ in WF_PIPELINES:
        key = f"catPipe{camel_key(pid.split('_') + ['title'])}"
        lines.append(f"    '{pid}' => l10n.{key},")
    lines.append("    _ => id,")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfPipelineSubtitle(AppLocalizations l10n, String id) => switch (id) {")
    for pid, _, subtitle, _ in WF_PIPELINES:
        key = f"catPipe{camel_key(pid.split('_') + ['subtitle'])}"
        lines.append(f"    '{pid}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfStepTitle(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {")
    for pid, _, _, steps in WF_PIPELINES:
        pid_c = camel_key(pid.split("_"))
        for step in steps:
            order = step[0]
            key = f"catPipe{camel_key([pid_c, f'step{order}', 'title'])}"
            lines.append(f"    ('{pid}', {order}) => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfStepDescription(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {")
    for pid, _, _, steps in WF_PIPELINES:
        pid_c = camel_key(pid.split("_"))
        for step in steps:
            order = step[0]
            key = f"catPipe{camel_key([pid_c, f'step{order}', 'desc'])}"
            lines.append(f"    ('{pid}', {order}) => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedWfStepRole(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {")
    for pid, _, _, steps in WF_PIPELINES:
        pid_c = camel_key(pid.split("_"))
        for step in steps:
            order = step[0]
            if len(step) > 3 and isinstance(step[3], str):
                key = f"catPipe{camel_key([pid_c, f'step{order}', 'role'])}"
                lines.append(f"    ('{pid}', {order}) => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedRoleGroup(AppLocalizations l10n, String groupEnglish) => switch (groupEnglish) {")
    for gid, group in ROLE_GROUPS:
        key = f"catRoleGroup{camel_key(gid.split('_'))}"
        lines.append(f"    '{group}' => l10n.{key},")
    lines.append("    _ => groupEnglish,")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedRoleTitle(AppLocalizations l10n, String roleId) => switch (roleId) {")
    for rid, title, *_ in ROLES:
        key = f"catRole{camel_key(rid.split('_'))}Title"
        lines.append(f"    '{rid}' => l10n.{key},")
    lines.append("    _ => roleId,")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedRoleSummary(AppLocalizations l10n, String roleId) => switch (roleId) {")
    for rid, _, summary, *_ in ROLES:
        key = f"catRole{camel_key(rid.split('_'))}Summary"
        lines.append(f"    '{rid}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedRoleModule(AppLocalizations l10n, String roleId, int index) => switch ((roleId, index)) {")
    for rid, _, _, _, mods, _ in ROLES:
        rc = camel_key(rid.split("_"))
        for i, m in enumerate(mods, 1):
            key = f"catRole{rc}Mod{i}"
            lines.append(f"    ('{rid}', {i}) => localizedCatalogLabel(l10n, l10n.{key}),")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedRoleTask(AppLocalizations l10n, String roleId, int index) => switch ((roleId, index)) {")
    for rid, _, _, _, _, tasks in ROLES:
        rc = camel_key(rid.split("_"))
        for i, t in enumerate(tasks, 1):
            key = f"catRole{rc}Task{i}"
            lines.append(f"    ('{rid}', {i}) => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedModuleEyebrow(AppLocalizations l10n, String configId) => switch (configId) {")
    for cfg, eyebrow, *_ in MODULE_CONFIGS:
        key = f"catMod{camel_key([cfg])}Eyebrow"
        lines.append(f"    '{cfg}' => l10n.{key},")
    lines.append("    _ => configId,")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedModuleTitle(AppLocalizations l10n, String configId) => switch (configId) {")
    for cfg, _, title, *_ in MODULE_CONFIGS:
        key = f"catMod{camel_key([cfg])}Title"
        lines.append(f"    '{cfg}' => localizedCatalogLabel(l10n, l10n.{key}),")
    lines.append("    _ => configId,")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedModuleSubtitle(AppLocalizations l10n, String configId) => switch (configId) {")
    for cfg, _, _, subtitle, _ in MODULE_CONFIGS:
        key = f"catMod{camel_key([cfg])}Subtitle"
        lines.append(f"    '{cfg}' => l10n.{key},")
    lines.append("    _ => '',")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedModuleTab(AppLocalizations l10n, String configId, String tabLabel) => switch ((configId, tabLabel)) {")
    for cfg, _, _, _, tabs in MODULE_CONFIGS:
        cc = camel_key([cfg])
        for tab_label, _ in tabs:
            tl = camel_key([tab_label.replace(" ", "")])
            key = f"catMod{cc}Tab{tl}"
            lines.append(f"    ('{cfg}', '{tab_label}') => localizedCatalogLabel(l10n, l10n.{key}),")
    lines.append("    _ => localizedCatalogLabel(l10n, tabLabel),")
    lines.append("  };")
    lines.append("")
    lines.append("String localizedModuleColumn(AppLocalizations l10n, String configId, String tabLabel, String column) => switch ((configId, tabLabel, column)) {")
    for cfg, _, _, _, tabs in MODULE_CONFIGS:
        cc = camel_key([cfg])
        for tab_label, cols in tabs:
            tl = camel_key([tab_label.replace(" ", "")])
            for col in cols:
                ck = camel_key([col.replace(" ", "")])
                key = f"catMod{cc}Col{tl}{ck}"
                lines.append(f"    ('{cfg}', '{tab_label}', '{col}') => l10n.{key},")
    lines.append("    _ => localizedCatalogLabel(l10n, column),")
    lines.append("  };")
    lines.append("")
    return "\n".join(lines)


def append_arb(path: Path, entries: dict):
    text = path.read_text(encoding="utf-8")
    if text.rstrip().endswith("}"):
        text = text.rstrip()[:-1].rstrip()
        if not text.endswith(","):
            text += ","
        text += "\n"
        for k, v in entries.items():
            v_esc = v.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
            text += f'  "{k}": "{v_esc}",\n'
        text += "}\n"
        path.write_text(text, encoding="utf-8")


def main():
    en, sw = build_entries()
    # Load comprehensive Swahili from separate JSON if exists
    sw_path = ROOT / "tool" / "catalog_sw.json"
    if sw_path.exists():
        sw.update(json.loads(sw_path.read_text(encoding="utf-8")))

    append_arb(LIB / "l10n" / "app_en.arb", en)
    append_arb(LIB / "l10n" / "app_sw.arb", sw)

    dart = gen_dart(en)
    out = LIB / "src" / "core" / "l10n" / "catalog_label_l10n.dart"
    out.write_text(dart, encoding="utf-8")
    print(f"Generated {len(en)} EN keys, {len(sw)} SW keys")
    print(f"Wrote {out}")


if __name__ == "__main__":
    main()
