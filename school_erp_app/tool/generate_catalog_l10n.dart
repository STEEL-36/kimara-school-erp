// ignore_for_file: avoid_print
import 'dart:io';

String camelKey(List<String> parts) =>
    parts.map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1)).join();

String catalogPart(String label) => label
    .split(RegExp(r'[^a-zA-Z0-9]+'))
    .where((part) => part.isNotEmpty)
    .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase())
    .join();

String routeKey(String route) =>
    route.replaceAll(RegExp(r'^/|/$'), '').replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');

void main() {
  final root = Directory.current;
  final lib = Directory('${root.path}/lib');
  final enPath = File('${lib.path}/l10n/app_en.arb');
  final swPath = File('${lib.path}/l10n/app_sw.arb');
  final dartPath = File('${lib.path}/src/core/l10n/catalog_label_l10n.dart');

  final en = <String, String>{};
  final sw = <String, String>{};

  void add(String key, String enVal, String swVal) {
    en[key] = enVal;
    sw[key] = swVal;
  }

  // Fedena areas
  final areas = [
    ('finance', 'Finance', 'Fedha', 'Fees, invoices, collections, and receipts', 'Ada, ankara, ukusanyaji, na risiti', '/finance'),
    ('academics', 'Academics', 'Masomo', 'Classes, subjects, timetable, attendance, and exams', 'Madarasa, masomo, ratiba, mahudhurio, na mitihani', '/academics'),
    ('students', 'Students', 'Wanafunzi', 'Admissions, directory, and student records', 'Uandikishaji, orodha, na rekodi za wanafunzi', '/students'),
    ('system_owner', 'System owner', 'Mmiliki wa mfumo', 'Institution configuration and platform health', 'Usanidi wa taasisi na afya ya jukwaa', '/system-owner'),
    ('boarding', 'Boarding', 'Bweni', 'Hostels, rooms, and allocations', 'Hosteli, vyumba, na mgao', '/boarding'),
    ('health', 'Health', 'Afya', 'Clinic and medical records', 'Kliniki na rekodi za matibabu', '/health'),
    ('security', 'Security', 'Usalama', 'Gate passes and visitors', 'Vibali vya lango na wageni', '/security'),
    ('transport', 'Transport', 'Usafiri', 'Fleet and routes', 'Gari na njia', '/transport'),
    ('kitchen', 'Kitchen', 'Jikoni', 'Meals and inventory', 'Milo na hesabu ya stoo', '/kitchen'),
    ('discipline', 'Discipline', 'Nidhamu', 'Conduct and incidents', 'Tabia na matukio', '/discipline'),
    ('parents', 'Parents', 'Wazazi', 'Guardians and family links', 'Walezi na uhusiano wa familia', '/parents'),
    ('hr', 'Human resources', 'Rasilimali watu', 'Employees, payroll, leave, and attendance', 'Wafanyakazi, mishahara, likizo, na mahudhurio', '/hr'),
    ('workflow', 'Workflow', 'Mtiririko wa kazi', 'Approvals and requests', 'Idhini na maombi', '/workflow'),
  ];

  final areaRoutes = <String, String>{};
  for (final a in areas) {
    final slug = a.$1;
    add('catArea${camelKey([slug, 'title'])}', a.$2, a.$3);
    add('catArea${camelKey([slug, 'subtitle'])}', a.$4, a.$5);
    areaRoutes[a.$6] = slug;
  }

  final subs = <(String, String, String, String, String)>[
    ('/finance/pending-admissions', 'Pending fee assignment', 'Kukabidhi ada inayosubiri', 'Accept students & assign installments', 'Kubali wanafunzi na mgao wa malipo'),
    ('/finance/invoices', 'Fee collection', 'Ukusanyaji wa ada', 'Invoices and outstanding balances', 'Ankara na salio lililobaki'),
    ('/finance/payments', 'Record payment', 'Rekodi malipo', 'Cash, mobile money, bank transfer', 'Taslimu, pesa kwa simu, uhamisho wa benki'),
    ('/finance/categories', 'Fee categories', 'Kategoria za ada', 'Tuition, transport, boarding fees', 'Ada ya masomo, usafiri, bweni'),
    ('/finance/scholarships', 'Scholarships & waivers', 'Ufadhili na msamaha', 'Discounts applied during billing', 'Punguzo wakati wa bili'),
    ('/finance/billing-runs', 'Billing runs', 'Mzunguko wa bili', 'Generate term invoices', 'Tengeneza ankara za muhula'),
    ('/finance/journal', 'General ledger', 'Leja kuu', 'Posted journal entries', 'Maingizo ya leja yaliyochapishwa'),
    ('/finance/chart-of-accounts', 'Chart of accounts', 'Chati ya akaunti', 'Ledger account codes', 'Nambari za akaunti za leja'),
    ('/reports', 'Fee reports', 'Ripoti za ada', 'Collection and defaulter reports', 'Ripoti za ukusanyaji na wadaiwa'),
    ('/academics/pending-admissions', 'Pending admissions', 'Uandikishaji unaosubiri', 'Accept students and assign class & stream', 'Kubali wanafunzi na mgao wa darasa na tawi'),
    ('/academics/students', 'Student academic management', 'Usimamizi wa masomo wa wanafunzi', 'Profiles, placement, transfers, report cards', 'Wasifu, uwekaji, uhamisho, ripoti za matokeo'),
    ('/academics/academic-year', 'Academic year & terms', 'Mwaka wa masomo na mihula', 'Years, terms, open/close/lock', 'Miaka, mihula, fungua/funga/funga'),
    ('/academics/classes', 'Classes', 'Madarasa', 'Sections and class teachers', 'Sehemu na walimu wa darasa'),
    ('/academics/curriculum', 'Curriculum & subjects', 'Mtaala na masomo', 'Subjects, categories, compulsory/elective', 'Masomo, kategoria, lazima/chaguo'),
    ('/academics/subjects', 'Subjects catalog', 'Orodha ya masomo', 'Subject centre and allocations', 'Kituo cha masomo na mgao'),
    ('/academics/teachers', 'Teacher allocation', 'Mgao wa walimu', 'Subject-class assignment & syllabus', 'Mgao wa somo-darasa na mtaala'),
    ('/academics/timetable-builder', 'Timetable builder', 'Kijenzi cha ratiba', 'Class, teacher & room timetables', 'Ratiba za darasa, mwalimu na chumba'),
    ('/academics/timetable', 'Timetable catalog', 'Orodha ya ratiba', 'Published period schedules', 'Ratiba za vipindi zilizochapishwa'),
    ('/academics/examinations', 'Examination management', 'Usimamizi wa mitihani', 'Setup, scheduling, invigilation', 'Usanidi, ratiba, uangalizi'),
    ('/academics/exams', 'Exams catalog', 'Orodha ya mitihani', 'Scheduled examinations list', 'Orodha ya mitihani iliyopangwa'),
    ('/academics/marks', 'Marks & approval', 'Alama na idhini', 'Teacher → HOD → Academic Master', 'Mwalimu → Mkuu wa idara → Mkuu wa masomo'),
    ('/academics/grading', 'Grading schemes', 'Mifumo ya alama', 'A–F scales, national schemes', 'Viwango A–F, mifumo ya kitaifa'),
    ('/academics/results', 'Result processing', 'Usindikaji wa matokeo', 'Rankings, GPA, divisions', 'Nafasi, GPA, mgawanyiko'),
    ('/academics/report-cards', 'Report cards', 'Ripoti za matokeo', 'Generate & publish PDF/Excel', 'Tengeneza na chapisha PDF/Excel'),
    ('/academics/promotions', 'Promotion management', 'Usimamizi wa kuendeleza', 'Automatic & manual promotion rules', 'Sheria za kuendeleza kiotomatiki na kwa mkono'),
    ('/academics/alumni', 'Alumni & graduates', 'Wahitimu na waliomaliza', 'Graduated students and academic history', 'Wanafunzi waliomaliza na historia ya masomo'),
    ('/academics/attendance/register', 'Attendance register', 'Daftari la mahudhurio', 'Daily roll call — mark P / A / L', 'Orodha ya kila siku — alama P / A / L'),
    ('/academics/attendance', 'Attendance report', 'Ripoti ya mahudhurio', 'Class-wise attendance summary', 'Muhtasari wa mahudhurio kwa darasa'),
    ('/academics/analytics', 'Academic analytics', 'Uchambuzi wa masomo', 'Performance dashboards', 'Dashibodi za utendaji'),
    ('/academics/communications', 'Academic communications', 'Mawasiliano ya masomo', 'SMS, email, app, parent portal', 'SMS, barua pepe, programu, lango la wazazi'),
    ('/students/directory', 'Student directory', 'Orodha ya wanafunzi', 'Search and open student 360°', 'Tafuta na fungua mwonekano wa wanafunzi 360°'),
    ('/students/admit', 'Admission', 'Uandikishaji', 'New student registration', 'Usajili mpya wa mwanafunzi'),
    ('/students/batch', 'Batch registration', 'Usajili wa kundi', 'Excel template upload for bulk admission', 'Pakia kiolezo cha Excel kwa uandikishaji wa kundi'),
    ('/system-owner/analytics', 'Platform analytics', 'Uchambuzi wa jukwaa', 'Multi-school KPIs and breakdown', 'Viashiria vya shule nyingi na mgawanyiko'),
    ('/system-owner/dashboard', 'Platform dashboard', 'Dashibodi ya jukwaa', 'System owner control center', 'Kituo cha udhibiti cha mmiliki wa mfumo'),
    ('/settings', 'Institution settings', 'Mipangilio ya taasisi', 'Branding, modules, and school configuration', 'Chapa, moduli, na usanidi wa shule'),
    ('/boarding/pending-admissions', 'Pending admissions (head matron)', 'Uandikishaji unaosubiri (mkuu wa bweni)', 'Accept boarding students and assign dormitory', 'Kubali wanafunzi wa bweni na mgao wa hosteli'),
    ('/boarding-guardian/pending-admissions', 'Pending bed assignments', 'Mgao wa vitanda unaosubiri', 'Dormitory matron assigns room and bed', 'Mlezi wa hosteli anagawa chumba na kitanda'),
    ('/boarding/dormitories', 'Dormitories', 'Hosteli', 'Capacity and occupancy', 'Uwezo na umiliki'),
    ('/boarding/allocations', 'Room allocation', 'Mgao wa vyumba', 'Assign beds to students', 'Gawa vitanda kwa wanafunzi'),
    ('/health/records', 'Medical records', 'Rekodi za matibabu', 'Allergies and chronic conditions', 'Mzio na hali sugu'),
    ('/health/visits', 'Clinic visits', 'Ziara za kliniki', "Today's visits and outcomes", 'Ziara za leo na matokeo'),
    ('/security/gate-passes', 'Gate passes', 'Vibali vya lango', 'Student exit permissions', 'Ruhusa za kutoka kwa wanafunzi'),
    ('/security/visitors', 'Visitors', 'Wageni', 'Check-in and check-out', 'Kuingia na kutoka'),
    ('/transport/pending-admissions', 'Pending admissions', 'Uandikishaji unaosubiri', 'Head driver: assign bus, driver & route', 'Mkuu wa madereva: gawa basi, dereva na njia'),
    ('/transport/vehicles', 'Vehicles', 'Magari', 'Buses and drivers', 'Mabasi na madereva'),
    ('/transport/routes', 'Routes', 'Njia', 'Stops and student lists', 'Vituo na orodha za wanafunzi'),
    ('/kitchen/meals', 'Meal schedule', 'Ratiba ya milo', 'Daily menus', 'Menyu za kila siku'),
    ('/kitchen/inventory', 'Inventory', 'Hesabu ya stoo', 'Stock and reorder levels', 'Akiba na viwango vya kuagiza tena'),
    ('/discipline/cases', 'Discipline cases', 'Kesi za nidhamu', 'Open and closed incidents', 'Matukio yaliyo wazi na yaliyofungwa'),
    ('/parents/directory', 'Parent directory', 'Orodha ya wazazi', 'Guardian accounts', 'Akaunti za walezi'),
    ('/hr/employees', 'Employees', 'Wafanyakazi', 'Staff records and profiles', 'Rekodi na wasifu wa wafanyakazi'),
    ('/hr/payroll', 'Payroll', 'Mishahara', 'Salary runs and payslips', 'Mzunguko wa mishahara na risiti za mshahara'),
    ('/hr/leave', 'Leave', 'Likizo', 'Applications and approvals', 'Maombi na idhini'),
    ('/hr/attendance', 'Attendance', 'Mahudhurio', 'Daily staff attendance', 'Mahudhurio ya kila siku ya wafanyakazi'),
    ('/hr/performance', 'Performance', 'Utendaji', 'Reviews and appraisals', 'Ukaguzi na tathmini'),
    ('/hr/disciplinary', 'Disciplinary', 'Nidhamu', 'Staff conduct records', 'Rekodi za tabia ya wafanyakazi'),
    ('/hr/training', 'Training', 'Mafunzo', 'Courses and certifications', 'Kozi na vyeti'),
    ('/hr/self-service', 'Self service', 'Huduma binafsi', 'Payslips and leave balances', 'Risiti za mshahara na salio la likizo'),
    ('/hr/reports', 'Reports', 'Ripoti', 'HR analytics and exports', 'Uchambuzi wa HR na uhamisho'),
    ('/workflow/systems', 'Systems & workflows', 'Mifumo na mtiririko wa kazi', 'Modules, pipelines, and role responsibilities', 'Moduli, mifumo, na majukumu ya majukumu'),
    ('/workflow/requests', 'My requests', 'Maombi yangu', 'Pending and completed', 'Yanayosubiri na yaliyokamilika'),
    ('/workflow/analytics', 'Analytics', 'Uchambuzi', 'SLA and throughput', 'SLA na kasi ya kazi'),
    ('/workflow/policy-settings', 'Policy settings', 'Mipangilio ya sera', 'Approval chains', 'Minyororo ya idhini'),
  ];

  for (final s in subs) {
    final rk = routeKey(s.$1);
    add('catSub${camelKey([rk, 'label'])}', s.$2, s.$3);
    add('catSub${camelKey([rk, 'subtitle'])}', s.$4, s.$5);
  }

  // Role groups
  final groups = {
    'Leadership & executive': 'Uongozi na utendaji',
    'Academic & teaching': 'Masomo na ufundishaji',
    'Student & family services': 'Huduma za wanafunzi na familia',
    'Finance & human resources': 'Fedha na rasilimali watu',
    'Transport & boarding': 'Usafiri na bweni',
    'Health & security': 'Afya na usalama',
    'Kitchen & support services': 'Jikoni na huduma za msaada',
    'Parents & platform': 'Wazazi na jukwaa',
  };
  for (final e in groups.entries) {
    final gid = e.key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    add('catRoleGroup${camelKey(gid.split('_'))}', e.key, e.value);
  }

  // Roles - abbreviated: add title/summary/tasks/mods from catalog
  void role(String id, String title, String titleSw, String summary, String summarySw, List<(String, String)> mods, List<(String, String)> tasks) {
    final rc = camelKey(id.split('_'));
    add('catRole${rc}Title', title, titleSw);
    add('catRole${rc}Summary', summary, summarySw);
    for (var i = 0; i < mods.length; i++) {
      add('catRole${rc}Mod${i + 1}', mods[i].$1, mods[i].$2);
    }
    for (var i = 0; i < tasks.length; i++) {
      add('catRole${rc}Task${i + 1}', tasks[i].$1, tasks[i].$2);
    }
  }

  role('super_admin', 'Super admin', 'Msimamizi mkuu', 'Platform owner — manages multiple schools, system configuration, and platform health.', 'Mmiliki wa jukwaa — anasimamia shule nyingi, usanidi wa mfumo, na afya ya jukwaa.', [('System owner', 'Mmiliki wa mfumo'), ('Settings', 'Mipangilio'), ('All modules (override)', 'Moduli zote (kibali)')], [('Create schools', 'Unda shule'), ('Platform dashboard', 'Dashibodi ya jukwaa'), ('Institution settings', 'Mipangilio ya taasisi'), ('Module enablement', 'Uwezeshaji wa moduli')]);
  role('administration', 'School administration', 'Utawala wa shule', 'School-level administrator — full ERP access, staff accounts, monitoring, and configuration.', 'Msimamizi wa kiwango cha shule — ufikiaji kamili wa ERP, akaunti za wafanyakazi, ufuatiliaji, na usanidi.', [('Students', 'Wanafunzi'), ('Academics', 'Masomo'), ('Finance', 'Fedha'), ('HR', 'HR'), ('Workflow', 'Mtiririko wa kazi'), ('School administration', 'Utawala wa shule'), ('Settings', 'Mipangilio'), ('Automation', 'Uendeshaji')], [('Staff account provisioning', 'Utoaji wa akaunti za wafanyakazi'), ('School monitoring', 'Ufuatiliaji wa shule'), ('Module configuration', 'Usanidi wa moduli'), ('Data import & onboarding', 'Uingizaji data na uanzishaji'), ('Workflow policy settings', 'Mipangilio ya sera ya mtiririko wa kazi')]);
  role('school_director', 'School / institution director', 'Mkurugenzi wa shule / taasisi', 'Executive oversight — approvals, analytics, department monitoring, strategy, and compliance.', 'Uangalizi wa uongozi — idhini, uchambuzi, ufuatiliaji wa idara, mkakati, na utii.', [('Executive', 'Uongozi'), ('Workflow', 'Mtiririko wa kazi'), ('Reports', 'Ripoti'), ('Communication center', 'Kituo cha mawasiliano'), ('Audit', 'Ukaguzi')], [('Approval center', 'Kituo cha idhini'), ('Executive analytics', 'Uchambuzi wa uongozi'), ('Department monitoring', 'Ufuatiliaji wa idara'), ('Strategic goals', 'Malengo ya kimkakati'), ('Risk & compliance', 'Hatari na utii'), ('Admissions oversight', 'Uangalizi wa uandikishaji')]);
  role('headmaster', 'Headmaster', 'Mkuu wa shule', 'School leadership with full operational access — leads from headmaster modules and can open any role workspace as support when needed.', 'Uongozi wa shule na ufikiaji kamili wa shughuli — anaongoza kutoka moduli za mkuu wa shule na anaweza kufungua nafasi ya kazi ya jukumu lolote inapohitajika.', [('Headmaster leadership hub', 'Kitovu cha uongozi cha mkuu wa shule'), ('All support role workspaces', 'Nafasi zote za kazi za msaada'), ('Students', 'Wanafunzi'), ('Academics', 'Masomo'), ('Finance', 'Fedha'), ('HR', 'HR'), ('Transport', 'Usafiri'), ('Boarding', 'Bweni'), ('Health', 'Afya'), ('Security', 'Usalama'), ('Kitchen', 'Jikoni'), ('Discipline', 'Nidhamu'), ('Workflow', 'Mtiririko wa kazi'), ('School settings', 'Mipangilio ya shule')], [('Leadership dashboard & approvals', 'Dashibodi ya uongozi na idhini'), ('Admissions & student oversight', 'Uandikishaji na uangalizi wa wanafunzi'), ('Step into any role workspace (support modules)', 'Ingia nafasi ya kazi ya jukumu lolote (moduli za msaada)'), ('Cross-department reports & audit', 'Ripoti na ukaguzi wa idara mbalimbali'), ('Staff accounts & school configuration', 'Akaunti za wafanyakazi na usanidi wa shule')]);
  role('academic_master', 'Academic master', 'Mkuu wa masomo', 'Leads teaching & learning — curriculum, exams, marks approval chain, promotions, and admissions.', 'Anaongoza ufundishaji na kujifunza — mtaala, mitihani, mnyororo wa idhini ya alama, kuendeleza, na uandikishaji.', [('Academics', 'Masomo'), ('Students (pending admissions)', 'Wanafunzi (uandikishaji unaosubiri)'), ('Workflow', 'Mtiririko wa kazi')], [('Pending admissions', 'Uandikishaji unaosubiri'), ('Curriculum & subjects', 'Mtaala na masomo'), ('Timetable & exams', 'Ratiba na mitihani'), ('Marks & result processing', 'Alama na usindikaji wa matokeo'), ('Report cards & promotions', 'Ripoti za matokeo na kuendeleza'), ('Academic analytics', 'Uchambuzi wa masomo'), ('Leave escalations', 'Kuongezeka kwa likizo')]);
  role('academic_staff', 'Academic staff (HOD)', 'Wafanyakazi wa masomo (Mkuu wa idara)', 'Head of department — reviews and approves class marks before Academic Master publishes results.', 'Mkuu wa idara — anakagua na kuidhinisha alama za darasa kabla Mkuu wa masomo hachapisha matokeo.', [('Academics', 'Masomo')], [('HOD marks approval', 'Idhini ya alama za Mkuu wa idara')]);
  role('class_teacher', 'Class teacher', 'Mwalimu wa darasa', 'Owns one class — attendance, welfare, discipline, parent contact, and leave recommendations.', 'Anamiliki darasa moja — mahudhurio, ustawi, nidhamu, mawasiliano na wazazi, na mapendekezo ya likizo.', [('Class teacher workspace', 'Nafasi ya kazi ya mwalimu wa darasa'), ('Student leave', 'Likizo ya mwanafunzi'), ('Discipline', 'Nidhamu'), ('Academics', 'Masomo')], [('Class students & attendance', 'Wanafunzi wa darasa na mahudhurio'), ('Leave requests review', 'Ukaguzi wa maombi ya likizo'), ('Discipline records', 'Rekodi za nidhamu'), ('Parent communication', 'Mawasiliano na wazazi'), ('Promotion recommendations', 'Mapendekezo ya kuendeleza'), ('Exam monitoring', 'Ufuatiliaji wa mitihani')]);
  role('subject_teacher', 'Subject teacher', 'Mwalimu wa somo', 'Teaches assigned subjects — marks entry, assessments, lesson planning, and subject attendance.', 'Anafundisha masomo yaliyogawiwa — uingizaji wa alama, tathmini, mipango ya masomo, na mahudhurio ya somo.', [('Subject teacher workspace', 'Nafasi ya kazi ya mwalimu wa somo'), ('Academics (marks)', 'Masomo (alama)'), ('Student leave', 'Likizo ya mwanafunzi')], [('Marks entry & assessments', 'Uingizaji wa alama na tathmini'), ('Subject attendance', 'Mahudhurio ya somo'), ('Lesson planning & syllabus', 'Mipango ya masomo na mtaala'), ('Report card remarks', 'Maoni ya ripoti za matokeo'), ('Discipline referrals', 'Rufaa za nidhamu'), ('Parent notices', 'Taarifa kwa wazazi')]);
  role('school_secretary', 'School secretary', 'Katibu wa shule', 'Front office — student/staff records, correspondence, admissions paperwork, and certificates.', 'Ofisi ya mbele — rekodi za wanafunzi/wafanyakazi, mawasiliano, nyaraka za uandikishaji, na vyeti.', [('Students', 'Wanafunzi'), ('HR (records)', 'HR (rekodi)'), ('Parents', 'Wazazi'), ('Workflow', 'Mtiririko wa kazi')], [('Student & staff records', 'Rekodi za wanafunzi na wafanyakazi'), ('Admissions paperwork', 'Nyaraka za uandikishaji'), ('Correspondence & meetings', 'Mawasiliano na mikutano'), ('Certificates & documents', 'Vyeti na nyaraka'), ('Visitor log', 'Daftari la wageni')]);
  role('accounts_staff', 'Accounts staff', 'Wafanyakazi wa fedha', 'Finance officer — assigns fees at admission, invoices students, and records payments.', 'Afisa wa fedha — anagawa ada wakati wa uandikishaji, anatoa ankara, na anarekodi malipo.', [('Finance', 'Fedha'), ('Students (pending fee assignment)', 'Wanafunzi (kukabidhi ada kunasubiri)'), ('Reports', 'Ripoti')], [('Pending fee assignment', 'Kukabidhi ada kunasubiri'), ('Fee collection & invoices', 'Ukusanyaji wa ada na ankara'), ('Record payments', 'Rekodi malipo'), ('Fee categories', 'Kategoria za ada'), ('Collection reports', 'Ripoti za ukusanyaji')]);
  role('hr_staff', 'HR staff', 'Wafanyakazi wa HR', 'Human resources — employee enrollment, payroll, leave, attendance, and staff records only.', 'Rasilimali watu — uandikishaji wa wafanyakazi, mishahara, likizo, mahudhurio, na rekodi za wafanyakazi pekee.', [('Human resources', 'Rasilimali watu'), ('Workflow (staff leave)', 'Mtiririko wa kazi (likizo ya wafanyakazi)')], [('Employee enrollment', 'Uandikishaji wa wafanyakazi'), ('Payroll runs & payslips', 'Mzunguko wa mishahara na risiti'), ('Leave management', 'Usimamizi wa likizo'), ('Attendance records', 'Rekodi za mahudhurio'), ('Staff documents', 'Nyaraka za wafanyakazi')]);
  role('head_driver', 'Head driver', 'Mkuu wa madereva', 'Transport manager — fleet, routes, drivers, and assigning day scholars to buses.', 'Meneja wa usafiri — gari, njia, madereva, na mgao wa wanafunzi wa mchana kwenye mabasi.', [('Transport', 'Usafiri'), ('Students (pending transport admissions)', 'Wanafunzi (uandikishaji wa usafiri unasubiri)')], [('Pending transport admissions', 'Uandikishaji wa usafiri unasubiri'), ('Vehicle & driver management', 'Usimamizi wa magari na madereva'), ('Route planning', 'Mipango ya njia'), ('Daily operations', 'Shughuli za kila siku'), ('Fuel & safety compliance', 'Mafuta na utii wa usalama')]);
  role('driver', 'Driver', 'Dereva', 'Runs assigned route — daily inspections, passenger lists, trips, and incident reporting.', 'Anaendesha njia iliyogawiwa — ukaguzi wa kila siku, orodha za abiria, safari, na ripoti za matukio.', [('Driver workspace', 'Nafasi ya kazi ya dereva'), ('Transport', 'Usafiri')], [('Daily vehicle inspection', 'Ukaguzi wa kila siku wa gari'), ('Passenger verification', 'Uthibitishaji wa abiria'), ('Trip management', 'Usimamizi wa safari'), ('Fuel recording', 'Rekodi ya mafuta'), ('Incident reporting', 'Ripoti za matukio')]);
  role('head_boarding', 'Head matron (head boarding)', 'Mkuu wa bweni (mkuu wa hosteli)', 'Boarding lead — accepts boarding students, assigns dormitories, and oversees hostel operations.', 'Anaongoza bweni — anakubali wanafunzi wa bweni, anagawa hosteli, na anasimamia shughuli za hosteli.', [('Boarding', 'Bweni'), ('Students (pending boarding admissions)', 'Wanafunzi (uandikishaji wa bweni unasubiri)'), ('Student leave', 'Likizo ya mwanafunzi')], [('Pending boarding admissions', 'Uandikishaji wa bweni unasubiri'), ('Hostel & room allocation', 'Hosteli na mgao wa vyumba'), ('Boarding attendance', 'Mahudhurio ya bweni'), ('Welfare & discipline', 'Ustawi na nidhamu'), ('Visitor management', 'Usimamizi wa wageni')]);
  role('boarding_guardian', 'Boarding guardian (matron / patron)', 'Mlezi wa bweni (mlezi / mlezi wa kiume)', 'Dormitory care — assigns beds, roll call, welfare, health monitoring, and room inspections.', 'Utunzaji wa hosteli — anagawa vitanda, orodha, ustawi, ufuatiliaji wa afya, na ukaguzi wa vyumba.', [('Boarding', 'Bweni'), ('Students (pending bed assignment)', 'Wanafunzi (mgao wa kitanda unasubiri)'), ('Health', 'Afya')], [('Pending bed assignments', 'Mgao wa vitanda unasubiri'), ('Roll call & welfare', 'Orodha na ustawi'), ('Health monitoring', 'Ufuatiliaji wa afya'), ('Room inspection', 'Ukaguzi wa chumba'), ('Leave monitoring', 'Ufuatiliaji wa likizo')]);
  role('school_doctor', 'School doctor', 'Daktari wa shule', 'Clinical lead — diagnoses, sick bay, referrals, medical leave, and health screenings.', 'Anaongoza kliniki — utambuzi, chumba cha wagonjwa, rufaa, likizo ya matibabu, na uchunguzi wa afya.', [('Health', 'Afya'), ('Student leave (medical)', 'Likizo ya mwanafunzi (matibabu)'), ('Workflow', 'Mtiririko wa kazi')], [('Clinic visits & sick bay', 'Ziara za kliniki na chumba cha wagonjwa'), ('Medical leave approval', 'Idhini ya likizo ya matibabu'), ('Hospital referrals', 'Rufaa za hospitali'), ('Health screenings', 'Uchunguzi wa afya'), ('Sports clearance', 'Idhini ya michezo')]);
  role('school_nurse', 'School nurse', 'Muuguzi wa shule', 'Front-line clinic — visits, first aid, medication, and draft referrals to the doctor.', 'Mstari wa mbele wa kliniki — ziara, huduma ya kwanza, dawa, na rasimu za rufaa kwa daktari.', [('Health', 'Afya')], [('Clinic visits', 'Ziara za kliniki'), ('Sick bay & first aid', 'Chumba cha wagonjwa na huduma ya kwanza'), ('Medication administration', 'Utawala wa dawa'), ('Chronic condition monitoring', 'Ufuatiliaji wa hali sugu'), ('Daily medical log', 'Rekodi ya kila siku ya matibabu')]);
  role('head_security', 'Head of security', 'Mkuu wa usalama', 'Campus security command — personnel, gate passes, access control, incidents, and emergencies.', 'Amri ya usalama wa chuo — wafanyakazi, vibali vya lango, udhibiti wa ufikiaji, matukio, na dharura.', [('Security', 'Usalama'), ('Student leave', 'Likizo ya mwanafunzi'), ('Workflow', 'Mtiririko wa kazi')], [('Gate passes', 'Vibali vya lango'), ('Visitor & vehicle logs', 'Rekodi za wageni na magari'), ('Security incidents', 'Matukio ya usalama'), ('Duty rosters', 'Orodha za zamu'), ('Emergency drills', 'Mazoezi ya dharura')]);
  role('security_guard', 'Security guard', 'Mlinzi wa usalama', 'On-duty guard — verifies visitors, controls student exits, patrols, and reports incidents.', 'Mlinzi anayehudumu — anathibitisha wageni, anadhibiti kutoka kwa wanafunzi, anafanya doria, na anaripoti matukio.', [('Security', 'Usalama')], [('Visitor management', 'Usimamizi wa wageni'), ('Student exit control', 'Udhibiti wa kutoka kwa wanafunzi'), ('Patrol reporting', 'Ripoti za doria'), ('Incident reporting', 'Ripoti za matukio'), ('Emergency response', 'Mwitikio wa dharura')]);
  role('discipline_officer', 'Discipline officer', 'Afisa wa nidhamu', 'Investigates misconduct — cases, warnings, suspensions, and counseling referrals.', 'Anachunguza tabia mbaya — kesi, onyo, kusimamishwa, na rufaa za ushauri.', [('Discipline', 'Nidhamu'), ('Workflow', 'Mtiririko wa kazi')], [('Discipline cases', 'Kesi za nidhamu'), ('Investigations', 'Uchunguzi'), ('Warnings & suspensions', 'Onyo na kusimamishwa'), ('Counseling referrals', 'Rufaa za ushauri'), ('Parent communication', 'Mawasiliano na wazazi')]);
  role('head_chef', 'Head chef', 'Mkuu wa jikoni', 'Kitchen operations — meal planning, inventory, staff, hygiene, and service.', 'Shughuli za jikoni — mipango ya milo, hesabu, wafanyakazi, usafi, na huduma.', [('Kitchen', 'Jikoni')], [('Meal planning & menus', 'Mipango ya milo na menyu'), ('Kitchen inventory', 'Hesabu ya jikoni'), ('Food safety & preparation', 'Usalama wa chakula na maandalizi'), ('Special diets', 'Lishe maalum'), ('Wastage tracking', 'Ufuatiliaji wa upotevu')]);
  role('printing_officer', 'Printing officer', 'Afisa wa uchapishaji', 'Print shop — manages queue, printers, inventory, scanning, and print logs.', 'Duka la uchapishaji — anasimamia foleni, printa, hesabu, skana, na rekodi za uchapishaji.', [('Printing officer workspace', 'Nafasi ya kazi ya afisa wa uchapishaji')], [('Print queue', 'Foleni ya uchapishaji'), ('Printer maintenance', 'Matengenezo ya printa'), ('Inventory & scanning', 'Hesabu na skana'), ('Print logs & reports', 'Rekodi na ripoti za uchapishaji')]);
  role('parent', 'Parent / guardian', 'Mzazi / mlezi', 'Parent portal — views child progress, pays fees, requests leave, and receives school notices.', 'Lango la wazazi — anaona maendeleo ya mtoto, analipa ada, anaomba likizo, na anapokea taarifa za shule.', [('Parent portal', 'Lango la wazazi'), ('Finance (fees)', 'Fedha (ada)'), ('Student leave', 'Likizo ya mwanafunzi')], [('Student profile & attendance', 'Wasifu na mahudhurio ya mwanafunzi'), ('Results & report cards', 'Matokeo na ripoti za matokeo'), ('Fee balances & payments', 'Salio la ada na malipo'), ('Leave requests', 'Maombi ya likizo'), ('Transport & health updates', 'Sasisho za usafiri na afya'), ('School announcements', 'Matangazo ya shule')]);

  // WF systems
  final wfSystems = [
    ('/students', 'Students', 'Wanafunzi', 'Admission, directory, student 360°', 'Uandikishaji, orodha, mwonekano wa wanafunzi 360°'),
    ('/academics', 'Academics', 'Masomo', 'Classes, timetable, exams, attendance', 'Madarasa, ratiba, mitihani, mahudhurio'),
    ('/finance', 'Finance', 'Fedha', 'Fees, invoices, payments, reports', 'Ada, ankara, malipo, ripoti'),
    ('/hr', 'Human resources', 'Rasilimali watu', 'Employees, payroll, leave, attendance', 'Wafanyakazi, mishahara, likizo, mahudhurio'),
    ('/transport', 'Transport', 'Usafiri', 'Fleet, routes, student assignments', 'Gari, njia, mgao wa wanafunzi'),
    ('/boarding', 'Boarding', 'Bweni', 'Dormitories, rooms, bed allocation', 'Hosteli, vyumba, mgao wa vitanda'),
    ('/health', 'Health', 'Afya', 'Clinic visits and medical records', 'Ziara za kliniki na rekodi za matibabu'),
    ('/security', 'Security', 'Usalama', 'Gate passes and visitors', 'Vibali vya lango na wageni'),
    ('/parents', 'Parents', 'Wazazi', 'Guardian accounts and portal', 'Akaunti za walezi na lango'),
    ('/discipline', 'Discipline', 'Nidhamu', 'Conduct cases and incidents', 'Kesi za tabia na matukio'),
    ('/kitchen', 'Kitchen', 'Jikoni', 'Meals and inventory', 'Milo na hesabu'),
    ('/workflow', 'Workflow', 'Mtiririko wa kazi', 'Approvals, requests, policy chains', 'Idhini, maombi, minyororo ya sera'),
    ('/school-admin', 'School administration', 'Utawala wa shule', 'Staff accounts, monitoring, settings', 'Akaunti za wafanyakazi, ufuatiliaji, mipangilio'),
  ];
  for (final s in wfSystems) {
    final rk = routeKey(s.$1);
    add('catSys${camelKey(rk.split('_'))}Title', s.$2, s.$3);
    add('catSys${camelKey(rk.split('_'))}Subtitle', s.$4, s.$5);
  }

  // Pipelines - key steps only via helper
  void pipe(String id, String title, String titleSw, String sub, String subSw, List<(int, String, String, String, String, String)> steps) {
    final pc = camelKey(id.split('_'));
    add('catPipe${pc}Title', title, titleSw);
    add('catPipe${pc}Subtitle', sub, subSw);
    for (final st in steps) {
      add('catPipe${pc}Step${st.$1}Title', st.$2, st.$3);
      add('catPipe${pc}Step${st.$1}Desc', st.$4, st.$5);
      add('catPipe${pc}Step${st.$1}Role', st.$6, st.$6); // roles often proper nouns
    }
  }

  pipe('student_admission', 'Student admission', 'Uandikishaji wa mwanafunzi', 'From registration to fully active enrolment', 'Kutoka usajili hadi uandikishaji kamili', [
    (1, 'Register student', 'Sajili mwanafunzi', 'Complete Tanzania admission form — identity, parents, documents, health & transport.', 'Jaza fomu ya uandikishaji ya Tanzania — utambulisho, wazazi, nyaraka, afya na usafiri.', 'Registry / Administration'),
    (2, 'Admission confirmation', 'Uthibitishaji wa uandikishaji', 'Interactive summary and downloadable PDF for parents and school records.', 'Muhtasari wa maingiliano na PDF inayopakuliwa kwa wazazi na rekodi za shule.', 'Registry'),
    (3, 'Academic approval', 'Idhini ya masomo', 'Assign or confirm class and stream — required before transport, boarding, or fees.', 'Gawa au thibitisha darasa na tawi — inahitajika kabla ya usafiri, bweni, au ada.', 'Academic office'),
    (4, 'Transport assignment', 'Mgao wa usafiri', 'Head driver assigns bus, driver, route, and pickup point for day scholars.', 'Mkuu wa madereva anagawa basi, dereva, njia, na kituo cha kuchukua kwa wanafunzi wa mchana.', 'Head driver'),
    (5, 'Boarding — dormitory', 'Bweni — hosteli', 'Head matron accepts boarding students and assigns a dormitory.', 'Mkuu wa bweni anakubali wanafunzi wa bweni na anagawa hosteli.', 'Head matron'),
    (6, 'Boarding — room & bed', 'Bweni — chumba na kitanda', 'Dormitory matron assigns room and bed within the dormitory.', 'Mlezi wa hosteli anagawa chumba na kitanda ndani ya hosteli.', 'Dormitory matron'),
    (7, 'Fee assignment', 'Mgao wa ada', 'Accounts assigns tuition installments and other charges.', 'Fedha inagawa awamu za ada na malipo mengine.', 'Accounts / Finance'),
    (8, 'Student active', 'Mwanafunzi hai', 'Student status becomes ACTIVE — full access to academics, finance, and portals.', 'Hali ya mwanafunzi inakuwa ACTIVE — ufikiaji kamili wa masomo, fedha, na malango.', 'All departments'),
  ]);

  pipe('employee_enrollment', 'Employee enrollment', 'Uandikishaji wa mfanyakazi', 'From HR registration to onboarded staff member', 'Kutoka usajili wa HR hadi mfanyakazi aliyeingizwa', [
    (1, 'Create employee record', 'Unda rekodi ya mfanyakazi', 'Basic info, employment, payroll, academic (teachers), medical, and document uploads.', 'Taarifa za msingi, ajira, mishahara, masomo (walimu), matibabu, na upakiaji wa nyaraka.', 'HR staff'),
    (2, 'Enrollment confirmation', 'Uthibitishaji wa uandikishaji', 'Interactive onboarding packet and downloadable PDF.', 'Kifurushi cha uanzishaji cha maingiliano na PDF inayopakuliwa.', 'HR staff'),
    (3, 'Teaching qualifications', 'Sifa za ufundishaji', 'Add subject qualifications and teaching licence for teaching staff.', 'Ongeza sifa za somo na leseni ya ufundishaji kwa wafanyakazi wa ufundishaji.', 'HR / Academic'),
    (4, 'System account', 'Akaunti ya mfumo', 'Administrator creates login, assigns role, and links to employee profile.', 'Msimamizi anaunda kuingia, anagawa jukumu, na anaunganisha na wasifu wa mfanyakazi.', 'School administrator'),
    (5, 'Payroll setup', 'Usanidi wa mishahara', 'Confirm bank details, statutory numbers, and salary for payroll runs.', 'Thibitisha maelezo ya benki, nambari za kisheria, na mshahara kwa mzunguko wa mishahara.', 'HR / Finance'),
    (6, 'Induction complete', 'Uanzishaji umekamilika', 'Employee is active — attendance, leave, and self-service available.', 'Mfanyakazi yuko hai — mahudhurio, likizo, na huduma binafsi zinapatikana.', 'Department head'),
  ]);

  pipe('student_leave', 'Student leave & gate pass', 'Likizo ya mwanafunzi na kibali cha lango', 'Parent request through clearance to exit', 'Ombi la mzazi kupitia utoaji hadi kutoka', [
    (1, 'Leave request', 'Ombi la likizo', 'Parent or guardian submits leave request via portal or class teacher.', 'Mzazi au mlezi anawasilisha ombi la likizo kupitia lango au mwalimu wa darasa.', 'Parent / Class teacher'),
    (2, 'Class teacher review', 'Ukaguzi wa mwalimu wa darasa', 'Class teacher confirms attendance impact and forwards request.', 'Mwalimu wa darasa anathibitisha athari ya mahudhurio na kusambaza ombi.', 'Class teacher'),
    (3, 'Approval chain', 'Mnyororo wa idhini', 'Headmaster, boarding, health, or security review depending on leave type.', 'Mkuu wa shule, bweni, afya, au usalama wanakagua kulingana na aina ya likizo.', 'Approvers'),
    (4, 'Gate pass issued', 'Kibali cha lango kimetolewa', 'Security issues gate pass for student exit and return.', 'Usalama unatoa kibali cha lango kwa kutoka na kurudi kwa mwanafunzi.', 'Security'),
  ]);

  pipe('hr_leave', 'Staff leave', 'Likizo ya wafanyakazi', 'Employee leave request and approval', 'Ombi na idhini ya likizo ya mfanyakazi', [
    (1, 'Request leave', 'Omba likizo', 'Employee submits annual, sick, maternity, or other leave with dates and reason.', 'Mfanyakazi anawasilisha likizo ya mwaka, ugonjwa, uzazi, au nyingine na tarehe na sababu.', 'Employee / HR'),
    (2, 'HR review', 'Ukaguzi wa HR', 'HR verifies balance, coverage, and forwards to headmaster if required.', 'HR inathibitisha salio, ufunikaji, na kusambaza kwa mkuu wa shule ikiwa inahitajika.', 'HR staff'),
    (3, 'Headmaster approval', 'Idhini ya mkuu wa shule', 'Final approval for extended or sensitive leave types.', 'Idhini ya mwisho kwa aina za likizo ndefu au nyeti.', 'Headmaster'),
    (4, 'Leave recorded', 'Likizo imerekodiwa', 'Approved leave updates balances and attendance expectations.', 'Likizo iliyoidhinishwa inasasisha salio na matarajio ya mahudhurio.', 'HR'),
  ]);

  pipe('marks_results', 'Marks & report cards', 'Alama na ripoti za matokeo', 'From teacher entry to published results', 'Kutoka uingizaji wa mwalimu hadi matokeo yaliyochapishwa', [
    (1, 'Enter marks', 'Ingiza alama', 'Subject teachers record continuous assessment and exam scores.', 'Walimu wa somo wanarekodi tathmini ya kuendelea na alama za mitihani.', 'Subject teacher'),
    (2, 'HOD approval', 'Idhini ya Mkuu wa idara', 'Head of department reviews and approves class marks.', 'Mkuu wa idara anakagua na kuidhinisha alama za darasa.', 'Head of department'),
    (3, 'Result processing', 'Usindikaji wa matokeo', 'Academic master computes rankings, GPA, and divisions.', 'Mkuu wa masomo anahesabu nafasi, GPA, na mgawanyiko.', 'Academic master'),
    (4, 'Generate report cards', 'Tengeneza ripoti za matokeo', 'Academic office generates draft report cards from approved results.', 'Ofisi ya masomo inatengeneza rasimu za ripoti kutoka matokeo yaliyoidhinishwa.', 'Academic office'),
    (5, 'Headmaster approval', 'Idhini ya mkuu wa shule', 'Headmaster reviews and approves — report cards are then released to parents automatically.', 'Mkuu wa shule anakagua na kuidhinisha — ripoti zinachapishwa kwa wazazi kiotomatiki.', 'Headmaster'),
  ]);

  pipe('fee_collection', 'Fee collection', 'Ukusanyaji wa ada', 'Assign charges, invoice, and collect payment', 'Gawa malipo, toa ankara, na ukusanye malipo', [
    (1, 'Fee assignment', 'Mgao wa ada', 'Assign fee structure during admission or at term start.', 'Gawa muundo wa ada wakati wa uandikishaji au mwanzo wa muhula.', 'Accounts'),
    (2, 'Invoices', 'Ankara', 'Generate invoices and track outstanding balances per student.', 'Tengeneza ankara na fuatilia salio kwa kila mwanafunzi.', 'Accounts'),
    (3, 'Record payment', 'Rekodi malipo', 'Collect cash, mobile money, or bank transfer and issue receipt.', 'Kusanya taslimu, pesa kwa simu, au uhamisho wa benki na toa risiti.', 'Cashier / Accounts'),
    (4, 'Reports', 'Ripoti', 'Collection summaries, defaulters, and financial reports.', 'Muhtasari wa ukusanyaji, wadaiwa, na ripoti za fedha.', 'Finance / Director'),
  ]);

  pipe('approvals_hub', 'Central approvals', 'Idhini kuu', 'All pending workflow requests in one place', 'Maombi yote yanayosubiri ya mtiririko wa kazi mahali pamoja', [
    (1, 'My requests', 'Maombi yangu', 'View requests you submitted and their current stage.', 'Angalia maombi uliyowasilisha na hatua yao ya sasa.', 'Any staff'),
    (2, 'Act on pending items', 'Chukua hatua kwenye vilivyosubiri', 'Approve, reject, or forward items assigned to your role.', 'Idhinisha, kataa, au sambaza vitu vilivyogawiwa kwa jukumu lako.', 'Approvers'),
    (3, 'Workflow analytics', 'Uchambuzi wa mtiririko wa kazi', 'SLA, throughput, and backlog monitoring.', 'SLA, kasi ya kazi, na ufuatiliaji wa mkondo.', 'Administration'),
    (4, 'Policy settings', 'Mipangilio ya sera', 'Configure approval chains per school structure.', 'Sanidi minyororo ya idhini kulingana na muundo wa shule.', 'School administrator'),
  ]);

  // Module configs
  void mod(String id, String eyebrow, String eyebrowSw, String title, String titleSw, String sub, String subSw, List<(String, String, List<(String, String)>)> tabs) {
    final cc = camelKey([id]);
    add('catMod${cc}Eyebrow', eyebrow, eyebrowSw);
    add('catMod${cc}Title', title, titleSw);
    add('catMod${cc}Subtitle', sub, subSw);
    for (final tab in tabs) {
      final tl = camelKey([tab.$1.replaceAll(' ', '')]);
      add('catMod${cc}Tab$tl', tab.$1, tab.$2);
      for (final col in tab.$3) {
        add('catMod${cc}Col$tl${catalogPart(col.$1)}', col.$1, col.$2);
      }
    }
  }

  mod('academics', 'Academic', 'Masomo', 'Academics', 'Masomo', 'Classes, subjects, timetables, attendance, and examinations', 'Madarasa, masomo, ratiba, mahudhurio, na mitihani', [
    ('Classes', 'Madarasa', [('Name', 'Jina'), ('Stream', 'Tawi'), ('Students', 'Wanafunzi'), ('Class teacher', 'Mwalimu wa darasa')]),
    ('Subjects', 'Masomo', [('Code', 'Msimbo'), ('Name', 'Jina'), ('Level', 'Kiwango'), ('Teacher', 'Mwalimu')]),
    ('Timetable', 'Ratiba', [('Class', 'Darasa'), ('Day', 'Siku'), ('Period', 'Kipindi'), ('Subject', 'Somo'), ('Room', 'Chumba')]),
    ('Attendance', 'Mahudhurio', [('Date', 'Tarehe'), ('Class', 'Darasa'), ('Present', 'Wapo'), ('Absent', 'Hawapo'), ('Late', 'Wamechelewa')]),
    ('Exams', 'Mitihani', [('Name', 'Jina'), ('Term', 'Muhula'), ('Start', 'Mwanzo'), ('End', 'Mwisho'), ('Status', 'Hali')]),
  ]);
  mod('boarding', 'Residential', 'Makazi', 'Boarding', 'Bweni', 'Dormitories, room allocations, and occupancy', 'Hosteli, mgao wa vyumba, na umiliki', [
    ('Dormitories', 'Hosteli', [('Name', 'Jina'), ('Gender', 'Jinsia'), ('Capacity', 'Uwezo'), ('Occupied', 'Imejaa')]),
    ('Allocations', 'Mgao', [('Student', 'Mwanafunzi'), ('Dormitory', 'Hosteli'), ('Room', 'Chumba'), ('Bed', 'Kitanda'), ('Status', 'Hali')]),
  ]);
  mod('health', 'Clinic', 'Kliniki', 'Health', 'Afya', 'Medical records, clinic visits, and medication tracking', 'Rekodi za matibabu, ziara za kliniki, na ufuatiliaji wa dawa', [
    ('Medical records', 'Rekodi za matibabu', [('Student', 'Mwanafunzi'), ('Blood group', 'Kundi la damu'), ('Allergies', 'Mzio'), ('Chronic', 'Sugu')]),
    ('Clinic visits', 'Ziara za kliniki', [('Student', 'Mwanafunzi'), ('Date', 'Tarehe'), ('Complaint', 'Lalamiko'), ('Outcome', 'Matokeo')]),
  ]);
  mod('security', 'Campus', 'Chuo', 'Security', 'Usalama', 'Gate passes, visitors, and clearance', 'Vibali vya lango, wageni, na utoaji', [
    ('Gate passes', 'Vibali vya lango', [('Student', 'Mwanafunzi'), ('Type', 'Aina'), ('From', 'Kutoka'), ('To', 'Hadi'), ('Status', 'Hali')]),
    ('Visitors', 'Wageni', [('Name', 'Jina'), ('Purpose', 'Madhumuni'), ('Host', 'Mwenyeji'), ('Check-in', 'Kuingia'), ('Status', 'Hali')]),
  ]);
  mod('discipline', 'Conduct', 'Tabia', 'Discipline', 'Nidhamu', 'Behavior cases, sanctions, and follow-up', 'Kesi za tabia, adhabu, na ufuatiliaji', [
    ('Cases', 'Kesi', [('Student', 'Mwanafunzi'), ('Incident', 'Tukio'), ('Date', 'Tarehe'), ('Sanction', 'Adhabu'), ('Status', 'Hali')]),
  ]);
  mod('transport', 'Fleet', 'Gari', 'Transport', 'Usafiri', 'Vehicles, routes, and student pickup', 'Magari, njia, na kuchukua wanafunzi', [
    ('Vehicles', 'Magari', [('Plate', 'Nambari'), ('Type', 'Aina'), ('Capacity', 'Uwezo'), ('Driver', 'Dereva'), ('Status', 'Hali')]),
    ('Routes', 'Njia', [('Name', 'Jina'), ('Vehicle', 'Gari'), ('Stops', 'Vituo'), ('Students', 'Wanafunzi')]),
  ]);
  mod('kitchen', 'Catering', 'Upishi', 'Kitchen', 'Jikoni', 'Meal schedules, dietary needs, and inventory', 'Ratiba za milo, mahitaji ya lishe, na hesabu', [
    ('Meals', 'Milo', [('Date', 'Tarehe'), ('Meal', 'Mlo'), ('Menu', 'Menyu'), ('Notes', 'Maelezo')]),
    ('Inventory', 'Hesabu', [('Item', 'Kipengee'), ('Quantity', 'Kiasi'), ('Unit', 'Kipimo'), ('Reorder at', 'Agiza tena katika')]),
  ]);
  mod('notifications', 'Comms', 'Mawasiliano', 'Notifications', 'Arifa', 'In-app, SMS, email, and push delivery', 'Ndani ya programu, SMS, barua pepe, na arifa', [
    ('All', 'Zote', [('Title', 'Kichwa'), ('Body', 'Mwili'), ('Channel', 'Njia'), ('Read', 'Imesomwa'), ('Created', 'Imeundwa')]),
  ]);
  mod('parents', 'Community', 'Jamii', 'Parents', 'Wazazi', 'Guardian accounts and student links', 'Akaunti za walezi na uhusiano wa wanafunzi', [
    ('Directory', 'Orodha', [('Name', 'Jina'), ('Email', 'Barua pepe'), ('Phone', 'Simu'), ('Children', 'Watoto')]),
  ]);

  final fedenaAreaTitleFns = <String, String>{};
  final fedenaAreaSubtitleFns = <String, String>{};
  final fedenaSubLabelFns = <String, String>{};
  final fedenaSubSubtitleFns = <String, String>{};

  for (final a in areas) {
    final slug = a.$1;
    final route = a.$6;
    fedenaAreaTitleFns[route] = 'catArea${camelKey([slug, 'title'])}';
    fedenaAreaSubtitleFns[route] = 'catArea${camelKey([slug, 'subtitle'])}';
  }

  for (final s in subs) {
    final rk = routeKey(s.$1);
    fedenaSubLabelFns[s.$1] = 'catSub${camelKey([rk, 'label'])}';
    fedenaSubSubtitleFns[s.$1] = 'catSub${camelKey([rk, 'subtitle'])}';
  }

  appendArb(enPath, en);
  appendArb(swPath, sw);
  dartPath.writeAsStringSync(generateDartFile(
    fedenaAreaTitleFns,
    fedenaAreaSubtitleFns,
    fedenaSubLabelFns,
    fedenaSubSubtitleFns,
    en.keys.toSet(),
  ));
  print('Generated ${en.length} catalog keys');
}

void appendArb(File path, Map<String, String> entries) {
  var text = path.readAsStringSync().trimRight();
  if (text.endsWith('}')) text = text.substring(0, text.length - 1).trimRight();
  if (text.endsWith(',')) text = text.substring(0, text.length - 1).trimRight();
  final buf = StringBuffer(text)..writeln();
  var first = true;
  for (final e in entries.entries) {
    if (!first) buf.writeln(',');
    first = false;
    final v = e.value.replaceAll('\\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n');
    buf.write('  "${e.key}": "$v"');
  }
  buf.writeln();
  buf.writeln('}');
  path.writeAsStringSync(buf.toString());
}

String generateDartFile(
  Map<String, String> areaTitles,
  Map<String, String> areaSubtitles,
  Map<String, String> subLabels,
  Map<String, String> subSubtitles,
  Set<String> allKeys,
) {
  final b = StringBuffer()
    ..writeln("import 'package:school_erp_app/l10n/app_localizations.dart';")
    ..writeln("import 'package:school_erp_app/src/core/l10n/nav_label_l10n.dart';")
    ..writeln()
    ..writeln('String localizedCatalogLabel(AppLocalizations l10n, String english) {')
    ..writeln('  final nav = localizedNavLabel(l10n, english);')
    ..writeln('  if (nav != english) return nav;')
    ..writeln('  return english;')
    ..writeln('}')
    ..writeln()
    ..writeln('String catL10n(AppLocalizations l10n, String key) => switch (key) {');
  for (final k in allKeys.toList()..sort()) {
    b.writeln("  '$k' => l10n.$k,");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  void fn(String name, Map<String, String> map, String fallbackExpr) {
    b.writeln('String $name(AppLocalizations l10n, String id) => switch (id) {');
    for (final e in map.entries) {
      b.writeln("  '${e.key}' => catL10n(l10n, '${e.value}'),");
    }
    b.writeln('  _ => $fallbackExpr,');
    b.writeln('};');
    b.writeln();
  }

  fn('localizedFedenaAreaTitle', areaTitles, 'localizedCatalogLabel(l10n, id)');
  fn('localizedFedenaAreaSubtitle', areaSubtitles, "''");
  fn('localizedFedenaSubmoduleLabel', subLabels, 'localizedCatalogLabel(l10n, id)');
  fn('localizedFedenaSubmoduleSubtitle', subSubtitles, "''");

  final wfRoutes = {
    '/students': ('catSysStudentsTitle', 'catSysStudentsSubtitle'),
    '/academics': ('catSysAcademicsTitle', 'catSysAcademicsSubtitle'),
    '/finance': ('catSysFinanceTitle', 'catSysFinanceSubtitle'),
    '/hr': ('catSysHrTitle', 'catSysHrSubtitle'),
    '/transport': ('catSysTransportTitle', 'catSysTransportSubtitle'),
    '/boarding': ('catSysBoardingTitle', 'catSysBoardingSubtitle'),
    '/health': ('catSysHealthTitle', 'catSysHealthSubtitle'),
    '/security': ('catSysSecurityTitle', 'catSysSecuritySubtitle'),
    '/parents': ('catSysParentsTitle', 'catSysParentsSubtitle'),
    '/discipline': ('catSysDisciplineTitle', 'catSysDisciplineSubtitle'),
    '/kitchen': ('catSysKitchenTitle', 'catSysKitchenSubtitle'),
    '/workflow': ('catSysWorkflowTitle', 'catSysWorkflowSubtitle'),
    '/school-admin': ('catSysSchoolAdminTitle', 'catSysSchoolAdminSubtitle'),
  };
  fn('localizedWfSystemTitle', {for (final e in wfRoutes.entries) e.key: e.value.$1}, 'localizedCatalogLabel(l10n, id)');
  fn('localizedWfSystemSubtitle', {for (final e in wfRoutes.entries) e.key: e.value.$2}, "''");

  final pipes = ['student_admission', 'employee_enrollment', 'student_leave', 'hr_leave', 'marks_results', 'fee_collection', 'approvals_hub'];
  fn('localizedWfPipelineTitle', {for (final p in pipes) p: 'catPipe${camelKey(p.split('_') + ['title'])}'}, 'id');
  fn('localizedWfPipelineSubtitle', {for (final p in pipes) p: 'catPipe${camelKey(p.split('_') + ['subtitle'])}'}, "''");

  b.writeln('String localizedWfStepTitle(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {');
  for (final k in allKeys.where((k) => k.contains('Step') && k.endsWith('Title'))) {
    final m = RegExp(r'catPipe(\w+)Step(\d+)Title').firstMatch(k);
    if (m == null) continue;
    final pipeName = m.group(1)!;
    final step = m.group(2)!;
    final pipeId = pipeName.replaceAllMapped(RegExp(r'([A-Z])'), (m) => '_${m.group(1)!.toLowerCase()}').replaceFirst('_', '');
    b.writeln("  ('$pipeId', $step) => catL10n(l10n, '$k'),");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  b.writeln('String localizedWfStepDescription(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {');
  for (final k in allKeys.where((k) => k.contains('Step') && k.endsWith('Desc'))) {
    final m = RegExp(r'catPipe(\w+)Step(\d+)Desc').firstMatch(k);
    if (m == null) continue;
    final pipeName = m.group(1)!;
    final step = m.group(2)!;
    final pipeId = _pipeIdFromCamel(pipeName);
    b.writeln("  ('$pipeId', $step) => catL10n(l10n, '$k'),");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  b.writeln('String localizedWfStepRole(AppLocalizations l10n, String pipelineId, int order) => switch ((pipelineId, order)) {');
  for (final k in allKeys.where((k) => k.contains('Step') && k.endsWith('Role'))) {
    final m = RegExp(r'catPipe(\w+)Step(\d+)Role').firstMatch(k);
    if (m == null) continue;
    final pipeName = m.group(1)!;
    final step = m.group(2)!;
    final pipeId = _pipeIdFromCamel(pipeName);
    b.writeln("  ('$pipeId', $step) => catL10n(l10n, '$k'),");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  final roleIds = ['super_admin', 'administration', 'school_director', 'headmaster', 'academic_master', 'academic_staff', 'class_teacher', 'subject_teacher', 'school_secretary', 'accounts_staff', 'hr_staff', 'head_driver', 'driver', 'head_boarding', 'boarding_guardian', 'school_doctor', 'school_nurse', 'head_security', 'security_guard', 'discipline_officer', 'head_chef', 'printing_officer', 'parent'];
  fn('localizedRoleTitle', {for (final r in roleIds) r: 'catRole${camelKey(r.split('_'))}Title'}, 'id');
  fn('localizedRoleSummary', {for (final r in roleIds) r: 'catRole${camelKey(r.split('_'))}Summary'}, "''");

  final groups = {
    'Leadership & executive': 'catRoleGroupLeadershipExecutive',
    'Academic & teaching': 'catRoleGroupAcademicTeaching',
    'Student & family services': 'catRoleGroupStudentFamilyServices',
    'Finance & human resources': 'catRoleGroupFinanceHumanResources',
    'Transport & boarding': 'catRoleGroupTransportBoarding',
    'Health & security': 'catRoleGroupHealthSecurity',
    'Kitchen & support services': 'catRoleGroupKitchenSupportServices',
    'Parents & platform': 'catRoleGroupParentsPlatform',
  };
  fn('localizedRoleGroup', groups, 'id');

  b.writeln('String localizedRoleModule(AppLocalizations l10n, String roleId, int index) => switch ((roleId, index)) {');
  for (final k in allKeys.where((k) => k.contains('Mod') && RegExp(r'Mod\d+$').hasMatch(k))) {
    final m = RegExp(r'catRole(\w+)Mod(\d+)').firstMatch(k);
    if (m == null) continue;
    final roleCamel = m.group(1)!;
    final idx = m.group(2)!;
    final roleId = roleCamel.replaceAllMapped(RegExp(r'([A-Z])'), (m) => '_${m.group(1)!.toLowerCase()}').replaceFirst('_', '');
    b.writeln("  ('$roleId', $idx) => catL10n(l10n, '$k'),");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  b.writeln('String localizedRoleTask(AppLocalizations l10n, String roleId, int index) => switch ((roleId, index)) {');
  for (final k in allKeys.where((k) => k.contains('Task') && RegExp(r'Task\d+$').hasMatch(k))) {
    final m = RegExp(r'catRole(\w+)Task(\d+)').firstMatch(k);
    if (m == null) continue;
    final roleCamel = m.group(1)!;
    final idx = m.group(2)!;
    final roleId = roleCamel.replaceAllMapped(RegExp(r'([A-Z])'), (m) => '_${m.group(1)!.toLowerCase()}').replaceFirst('_', '');
    b.writeln("  ('$roleId', $idx) => catL10n(l10n, '$k'),");
  }
  b.writeln("  _ => '',");
  b.writeln('};');
  b.writeln();

  final modIds = ['academics', 'boarding', 'health', 'security', 'discipline', 'transport', 'kitchen', 'notifications', 'parents'];
  fn('localizedModuleEyebrow', {for (final m in modIds) m: 'catMod${camelKey([m])}Eyebrow'}, 'id');
  fn('localizedModuleTitle', {for (final m in modIds) m: 'catMod${camelKey([m])}Title'}, 'id');
  fn('localizedModuleSubtitle', {for (final m in modIds) m: 'catMod${camelKey([m])}Subtitle'}, "''");

  b.writeln('String moduleConfigIdFromTitle(String title) => switch (title) {');
  b.writeln("  'Academics' => 'academics',");
  b.writeln("  'Boarding' => 'boarding',");
  b.writeln("  'Health' => 'health',");
  b.writeln("  'Security' => 'security',");
  b.writeln("  'Discipline' => 'discipline',");
  b.writeln("  'Transport' => 'transport',");
  b.writeln("  'Kitchen' => 'kitchen',");
  b.writeln("  'Notifications' => 'notifications',");
  b.writeln("  'Parents' => 'parents',");
  b.writeln("  _ => title.toLowerCase(),");
  b.writeln('};');
  b.writeln();

  b.writeln('String localizedModuleTab(AppLocalizations l10n, String configId, String tabLabel) => switch ((configId, tabLabel)) {');
  for (final k in allKeys.where((k) => k.contains('Tab') && !k.contains('Col'))) {
    final m = RegExp(r'catMod(\w+)Tab(\w+)').firstMatch(k);
    if (m == null) continue;
    final cfg = m.group(1)!.toLowerCase();
    // reverse lookup hard - skip, use localizedCatalogLabel fallback
  }
  b.writeln("  _ => localizedCatalogLabel(l10n, tabLabel),");
  b.writeln('};');
  b.writeln();

  b.writeln('String localizedModuleColumn(AppLocalizations l10n, String configId, String tabLabel, String column) => localizedCatalogLabel(l10n, column);');

  return b.toString();
}

String _pipeIdFromCamel(String camel) {
  return camel.replaceAllMapped(RegExp(r'([A-Z])'), (m) => '_${m.group(1)!.toLowerCase()}').replaceFirst('_', '');
}
