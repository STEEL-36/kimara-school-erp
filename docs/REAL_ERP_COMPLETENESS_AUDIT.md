# REAL ERP COMPLETENESS AUDIT — Phase 12

**Institution model:** Single school · Pre-primary + Primary (LOWER) + Secondary (SECONDARY)  
**Audit date:** 2026-06-13  
**Mode:** `USE_MYSQL_REPOSITORIES=false` (in-memory) + `TEST_FIXTURES=true` for dev  
**Excluded:** M-Pesa / mobile-money payment integration (by request)

---

## Executive summary

| Area | Completion | Notes |
|------|------------|-------|
| Academic engine | **88%** | Exam ID linkage, term guards, subject groups UI |
| Teacher allocation | **85%** | Duplicate prevention, workload, marks scoping |
| Class management | **72%** | Statistics, movement history, transfers |
| Results lifecycle | **88%** | `examinationId` filter + term lock on generate |
| Parent portal | **85%** | Contact/meeting persistence, per-student attendance |
| Boarding | **72%** | Relational SQL + dev seed + bed→student sync |
| Finance | **82%** | In-memory billing runs, fee structures, adjustments |
| HR | **82%** | Loans/promotions REST + repository wiring |
| Headmaster CC | **78%** | `SchoolAnalyticsService` live KPIs |
| Director CC | **75%** | Executive dashboard from analytics |
| Demo removal | **70%** | GenericApiList optional create; role pages use live APIs |

**Overall operational readiness: ~84%** — pilot-ready in-memory; production MySQL paths exist for boarding/finance when enabled.

---

## Phase 12 changes (this pass)

### Academic workflow
- **`examinationId`** on mark sheets, assessments, and `generateResults` (server + Flutter)
- **`AcademicTermGuard`** blocks marks, attendance, results, promotions when term LOCKED/CLOSED
- **Subject groups UI** — `subject_groups_page.dart` + `subjectGroupsProvider`
- **Result processing** — examination picker in generate dialog

### Attendance
- **`/api/v1/academics/attendance/mark`** accepts per-student `marks` map + persists to `AttendanceRecordsRepository`
- **Attendance register** sends per-student marks from Flutter
- Date-aware upsert in in-memory + MySQL attendance repos

### Finance (no M-Pesa)
- **`InMemoryFeeBillingService`** wired when MySQL off (fee structures, billing runs, adjustments)
- **`/api/v1/finance/adjustments`** GET/POST for discounts/credits in dev mode
- `InMemoryFinanceRepository.mergeInvoices()` for billing run output

### HR
- **`/api/v1/hr/loans`** GET/POST
- **`/api/v1/hr/promotions`** GET/POST
- Flutter `HrRepository` loan/promotion methods

### Parent portal
- **Contact update** persisted (`parent-contact-requests` catalog + in-memory store)
- **Meeting requests** — `POST/GET /api/v1/parent/meeting-requests`
- **ParentContactPage** — contact update + meeting forms

### Boarding
- **SQL migration** `038_boarding_relational.sql` (hostels, rooms, bed allocations)
- **Dev fixtures** — `InMemoryHeadBoardingRepository.seedDevFixtures()`
- **Bed assignment** syncs `assignedDormitory/Room/Bed` on student record

### Timetable
- **`/api/v1/academics/timetables`** proxies published entries from timetable engine

### Generic modules
- **`GenericApiListScreen`** — optional `allowCreate` with POST dialog (all ~88 list screens can create when enabled)

---

## Phase 11 changes (prior pass)

### Academic workflow
- **Promotion metrics** computed from results + attendance (`StudentAcademicMetrics`)
- **Report cards** include real `attendancePercent` from attendance records
- **Default grading scheme** auto-seeded (`grade-default`)
- **Subject groups** model + CRUD API (`/api/v1/academics/subject-groups`)
- **Class statistics** API (`/api/v1/academics/classes/statistics`, `/detail`)
- **Movement history** on student transfer (`StudentMovementStore`)
- **Streams** derived from enrolled students only (no fake A–D)
- **Analytics overview** subject analysis from approved mark sheets (no hardcoded subjects)

### Attendance
- **In-memory attendance repository** for dev (`InMemoryAttendanceRecordsRepository`)
- Class teacher attendance history persisted to catalog + records
- Parent portal reads attendance records first, then catalog fallback

### Parent portal
- `/api/v1/parent/children/{id}/homework`
- `/api/v1/parent/children/{id}/boarding`
- `/api/v1/parent/children/{id}/timetable` (child class/stream IDs)
- In-memory finance invoices linked to parent via student linkage

### Demo behavior removed
- `catalog_summary.dart` — all synthetic KPI defaults → zeros from real counts
- `class_teacher_service.dart` — real class average, subject performance, attendance trend
- Dashboard enrollment chart → `schoolDirectorDashboardProvider` trend
- Dashboard announcements → `announcementsProvider`
- Report card generate dialog (no hardcoded Form 4 A)
- Promotions page **Graduate** action added

---

## Module detail

### 1. Academic engine

| Stage | DB / storage | APIs | Providers (Flutter) | Screens | % |
|-------|--------------|------|---------------------|---------|---|
| Academic year | `academic_records` / in-memory | `/academics/academic-years` | `academicYearsProvider` | `academic_year_management_page` | 85 |
| Term | nested in year | term open/close/lock | same | same | 80 |
| Class | catalog `classes` + students | catalog + `/classes/statistics` | catalog hub | `academics_page`, `student_academic_management` | 65 |
| Stream | student `streamName` | `/academics/streams` | `academicStreamsProvider` | dropdowns | 55 |
| Subject | catalog + curriculum | `/curriculum/subjects` | `curriculumSubjectsProvider` | `curriculum_management_page` | 70 |
| Subject groups | `academic_records` SUBJECT_GROUP | `/academics/subject-groups` | `subjectGroupsProvider` | `subject_groups_page` | 80 |
| Teacher allocation | `TEACHER_ALLOCATION` | `/teachers/allocations` | `teacherAllocationsProvider` | `teacher_allocation_page` | 85 |
| Timetable | engine primary; catalog proxy | `/timetables/*`, `/academics/timetables` | `timetable_engine_provider` | `timetable_builder_page` | 75 |
| Attendance | `attendance_records` + catalog | AM per-student marks | role providers | `attendance_register_page` | 85 |
| Assessment | subject-teacher + examinations | `/subject-teacher/assessments` | ST providers | ST marks/assessments | 65 |
| Marks entry | `MARK_SHEET` | marks pipeline | `subjectTeacherMarksProvider` | `subject_teacher_marks_page` | 78 |
| Marks approval | `MARK_SHEET` status machine | hod/am approve | `pendingMarkApprovalsProvider` | `marks_approval_page` | 78 |
| Results | `RESULT_BUNDLE` | `/results/generate` + `examinationId` | `resultsProvider` | `result_processing_page` | 88 |
| Report cards | `REPORT_CARD` | generate/publish/export | `reportCardsProvider` | `report_cards_page` | 72 |
| Promotion | `PROMOTION` | ingest/approve/graduate | `pendingPromotionsProvider` | `promotions_page` | 70 |
| Graduation | student status | `/promotions/{id}/graduate` | `alumniListProvider` | `alumni_graduates_page` | 55 |

**Workflow gaps**
- Principal approval stage documented but not separate from AM
- M-Pesa / mobile-money payments intentionally not implemented

---

### 2. Teacher allocation

| Feature | Status |
|---------|--------|
| Assign subject/class/stream | ✅ |
| Class teacher assignment | ✅ HR sync |
| Substitute / invigilator roles | ⚠️ allocation `role` field exists; limited UI |
| Workload limits | ✅ `computeWorkload` |
| Duplicate prevention | ✅ |
| Marks scoping | ✅ `subject_teacher_service` allocation gate |
| Workload statistics UI | ✅ allocation analytics API |

---

### 3. Class management

| Feature | Status |
|---------|--------|
| Class capacity | ✅ from catalog `classes.capacity` |
| Current enrollment | ✅ `/classes/statistics` |
| Movement history | ✅ `/students/{id}/movement-history` |
| Stream transfer | ✅ `transferBetweenStreams` |
| Division transfer | ✅ `transferBetweenDivisions` |
| Promotion | ✅ via promotion workflow |
| Gender breakdown in stats | ⚠️ requires async registration lookup (detail page only) |

---

### 4. Results management

| Step | Status |
|------|--------|
| Create exam / assessment | ✅ |
| Teacher enter/submit marks | ✅ |
| HOD → AM approval | ✅ |
| Generate results + rankings | ✅ |
| Report cards + PDF export | ✅ |
| Permanent archive | ✅ `StudentAcademicSnapshot` + report card archive |
| Historical lookup | ✅ `listStudentAcademicHistory` |

---

### 5. Parent portal

| Feature | Data source | Status |
|---------|-------------|--------|
| Attendance | attendance_records → catalog | ✅ |
| Results / report cards | `AcademicResultsReadService` | ✅ |
| Fee balances | FinanceService invoices | ✅ (in-memory seeded) |
| Discipline | catalog CT + officer cases | ✅ |
| Announcements | academic announcements | ✅ |
| Homework | catalog assessments | ✅ API |
| Transport | student registration | ✅ |
| Boarding | student dormitory fields | ✅ API |
| Timetable | child class → timetable engine | ✅ |
| Online payment | — | ❌ |
| Meeting requests | — | ❌ |

**Screens:** `parent_dashboard_page`, `parent_dedicated_pages` (existing shell preserved)

---

### 6. Boarding

| Feature | Status |
|---------|--------|
| Dormitories / rooms / beds | Catalog JSON (`head-boarding` APIs) |
| Student bed allocation | `student_service` boarding assignment |
| Boarding attendance | Head boarding service |
| Visitors / gate passes | Security catalog |
| Leave requests | `student_leave_requests` (MySQL) |
| Relational hostel schema | ❌ |

**Completion: 55%**

---

### 7. Finance

| Feature | MySQL | In-memory |
|---------|-------|-----------|
| Fee structures | ✅ | empty |
| Invoices | ✅ | ✅ seeded for parent |
| Payments / receipts | ✅ | ✅ |
| Billing runs | ✅ | 503 |
| M-Pesa | ✅ sandbox | N/A |
| Scholarships / discounts | partial | partial |
| GL beyond payroll journal | ❌ | ❌ |

**Completion: 60%**

---

### 8. HR

| Feature | Status |
|---------|--------|
| Employee records | ✅ |
| Qualifications | ✅ |
| Leave / payroll | ✅ |
| Performance / disciplinary | ✅ repo; API partial |
| Staff loans / promotions | ❌ no routes |
| Teacher workload report | ✅ via allocation analytics |

**Completion: 65%**

---

### 9. Headmaster control center

| Feature | Status |
|---------|--------|
| Department overview | ✅ `HeadmasterService` + analytics |
| Academic / staff / discipline | ✅ live aggregates |
| Finance summary | ✅ |
| Approvals | ✅ workflow + HM repo |
| Reports export | ✅ |

**Screens:** `headmaster_dashboard_page` (unchanged shell)  
**Completion: 78%**

---

### 10. Director control center

| Feature | Status |
|---------|--------|
| School-wide KPIs | ✅ `SchoolAnalyticsService` |
| Enrollment trend | ✅ MySQL trends / student counts |
| Finance / academic / ops | ✅ |
| Audit logs | partial |
| Strategic KPIs | ✅ executive command center |

**Screens:** `school_director_dashboard_page`, `executive_command_center_page`  
**Completion: 75%**

---

### 11. Remaining demo / stub behavior

| Item | Priority | Status |
|------|----------|--------|
| ~88 `GenericApiListScreen` role pages | P1 | Open |
| `owner@dello.tz` dev seed | P1 | Gated off when TEST_FIXTURES |
| Payment gateway stubs (Airtel/Mixx) | P2 | Open |
| Firebase placeholder keys | P2 | Open |
| `sch-1` hardcoded tenant (app) | P2 | Open |
| HR/timetable `seedDemo()` dead code | P3 | Open |

---

## Recommended next steps (production)

1. **Enable MySQL** (`USE_MYSQL_REPOSITORIES=true`) + run migrations for finance, attendance, academic_records.
2. **Unify academic catalog** — single class/subject master in `academic_structure`.
3. **Relational boarding schema** — hostels, rooms, beds tables.
4. **Link examinations to mark sheets** by `examinationId`.
5. **Replace GenericApiList screens** with workflow UIs per role (no shell redesign).
6. **Parent M-Pesa payment** from portal.
7. **HR loans/promotions** routes + UI.

---

## Test credentials

`TEST_FIXTURES=true` · password `TestPass1!`  
See test fixture users at `school_erp_server/lib/src/testing/test_fixtures.dart`.

Parent demo: `parent-a@dello.test` — linked to students with fee invoices.
