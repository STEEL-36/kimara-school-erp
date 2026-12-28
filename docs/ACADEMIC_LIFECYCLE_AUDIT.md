# Enterprise Academic Workflow Audit

**Date:** 2026-06-04  
**Scope:** Full academic lifecycle from Academic Year through Alumni/Graduated status  
**Method:** Codebase audit — SQL migrations, server APIs/services, Flutter screens/providers, RBAC, Student 360, teacher dashboards, parent portal  
**Implementation status:** Audit only — no changes made

---

## Executive summary

Dello School ERP has **broad academic surface area** across server and Flutter: structured APIs on `academic_records` / `subject_teacher_records` (MySQL when `USE_MYSQL_REPOSITORIES=true`), role-specific workspaces (Academic Master, Class Teacher, Subject Teacher, Parent), and a recently strengthened **Teacher Allocation** workflow (Phase 11A).

The lifecycle is **not closed end-to-end**. The largest gap is the **marks pipeline bridge**: subject teachers save marks in `subject_teacher_records`, but Academic Master mark sheets in `academic_records` (`MARK_SHEET`) are never populated from those submissions. Downstream results, report cards, parent results, and Student 360 academics therefore depend on manual seeding or remain empty.

| Metric | Score |
|--------|------:|
| **End-to-end workflow readiness** | **54 / 100** |
| **Database schema coverage** | 72 / 100 |
| **API coverage** | 78 / 100 |
| **Flutter UI coverage** | 71 / 100 |
| **Cross-module integration** | 48 / 100 |
| **Production academic closure** | **Partial** |

---

## Lifecycle flow (current state)

```mermaid
flowchart TB
  subgraph structure [Structure — Mostly Connected]
    AY[Academic Year] --> T[Term]
    T --> CL[Class]
    CL --> ST[Stream]
    ST --> SUB[Subject]
    SUB --> TA[Teacher Allocation]
    TA --> TT[Timetable]
  end

  subgraph teaching [Teaching Ops — Fragmented]
    ATT[Attendance]
    ASM[Assessment]
    ME[Marks Entry]
  end

  subgraph outcomes [Outcomes — Disconnected Chain]
    MS[Mark Sheet AM_PENDING]
    MA[Marks Approval]
    GC[Grade / Results]
    RC[Report Cards]
    PR[Promotion]
    AL[Alumni]
  end

  subgraph portals [Portals]
    S360[Student 360]
    PAR[Parent Portal]
    TD[Teacher Dashboards]
  end

  TA --> ME
  ASM --> ME
  ME -->|SUBMITTED only| STR[subject_teacher_records]
  STR -.->|MISSING BRIDGE| MS
  MS --> MA --> GC --> RC
  GC --> PR
  PR -.->|no class update| CL
  RC -.->|stub| PAR
  RC -.->|placeholder panel| S360
  ATT --> S360
  TA --> S360
  ME --> TD
  MA --> TD
```

---

## Readiness scores by module

| # | Module | Status | DB | API | Flutter | Integration | Score |
|---|--------|--------|----|-----|---------|-------------|------:|
| 1 | Academic Year | **Partial** | Real | Complete | Partial | Shell bootstrap OK | **72** |
| 2 | Term | **Partial** | Embedded JSON | Complete | Partial | Used in filters; no term admin UI | **68** |
| 3 | Class | **Complete** | Real | Complete | Complete | Student assignment linked | **85** |
| 4 | Stream | **Partial** | String fields | Partial | Partial | Hardcoded A–D picklists | **65** |
| 5 | Subject | **Complete** | Real | Complete | Complete | Dual catalog paths | **80** |
| 6 | Teacher Allocation | **Complete** | Real | Complete | Complete | HR quals, timetable sync, marks auth | **92** |
| 7 | Timetable | **Partial** | Real | Complete | Complete | Two parallel systems | **78** |
| 8 | Attendance | **Partial** | Table unused | Partial | Complete | Three stores, not reconciled | **62** |
| 9 | Assessment | **Partial** | Real JSON | Partial | Partial | No create UI; no sheet bridge | **58** |
| 10 | Marks Entry | **Partial** | Real JSON | Complete | Complete | Allocation enforced; isolated store | **75** |
| 11 | Marks Approval | **Partial** | Real JSON | Partial | Complete | Approve/reject/lock only; no intake | **55** |
| 12 | Grade Calculation | **Partial** | Real JSON | Complete | Complete | Logic real; needs approved sheets | **70** |
| 13 | Report Cards | **Partial** | Real JSON | Complete | Complete | Placeholder attendance/conduct | **60** |
| 14 | Promotion | **Partial** | Dual models | Partial | Complete | Approval only; no execution | **50** |
| 15 | Alumni / Graduated | **Missing** | Status only | Missing | Missing | Manual PATCH only | **18** |

---

## Stage-by-stage audit

### 1. Academic Year

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `academic_records` (`record_type = ACADEMIC_YEAR`) — migration `019_academic_structure.sql`. MySQL JSON payload when `USE_MYSQL_REPOSITORIES=true`. |
| **APIs** | `GET/POST /api/v1/academics/academic-years`, `GET .../active`, `PUT .../{id}`, `POST .../{id}/activate`, `POST .../{id}/terms` |
| **Flutter** | `academic_year_management_page.dart` — generic read-only list via `academicYearsProvider` |
| **Providers** | `academicYearsProvider`, `activeAcademicYearProvider`, `academicYearBootstrapProvider` |
| **RBAC** | `canManageAcademics` for create/activate; `canAccessAcademics` for read |

**What works:** Year CRUD, activation (closes other active years), active year drives shell context.  
**Connected:** Bootstrap syncs global `academicYearProvider`; used in allocation/exam filters.  
**Disconnected:** Repository supports full lifecycle; UI does not expose create/activate/term management.  
**Placeholder:** Fallback year list `['2024–2025', '2025–2026', '2026–2027']` when API empty.

---

### 2. Term

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | No `terms` table — terms embedded in `AcademicYear.terms` JSON inside `academic_records` |
| **APIs** | `PUT /api/v1/academics/terms/{id}`, `POST .../{id}/open|close|lock` |
| **Flutter** | No dedicated term screen; term fields in exams, allocations, report card generate dialog |
| **Providers** | Shared academic year providers; `examinationsProvider`, `teacherAllocationsProvider` consume terms |
| **RBAC** | Same as academic year management |

**What works:** Multiple terms per year (model + API). Term status OPEN / CLOSED / LOCKED.  
**Connected:** Academic Master dashboard reads open term from active year.  
**Disconnected:** No term administration UI.  
**Placeholder:** Hardcoded `'Term II'` in several generate dialogs.

**Answer I — Multiple terms in one academic year?** **Yes** (data model and API).

---

### 3. Class

| Layer | Finding |
|-------|---------|
| **Status** | **Complete** |
| **Database** | `school_class_levels` (migration `006`); `students.class_name`; catalog `classes` in `erp_catalog_records` |
| **APIs** | Structured: `/api/v1/academics/school-structure/{schoolId}/levels`. Legacy: `/api/v1/academics/classes`. Student: `bulk-assign/academic`, `transfer` |
| **Flutter** | `/academics/classes` via `AcademicsSectionPage` + `ErpModuleHubPage`; `student_academic_management_page.dart` |
| **Providers** | `modulesRepositoryProvider`, `studentsProvider`, `admissionClassOptionsProvider` |
| **RBAC** | `canManageAcademics` / `canAssignAcademicStudents` |

**What works:** Class listing, student class assignment, pending admission approval.  
**Connected:** Promotions, marks, timetable, allocations all reference `className`.  
**Real data:** MySQL when enabled.

---

### 4. Stream

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | **No streams table.** `students.stream_name`, `staff_*_assignments.stream_name`, timetable `stream_id` |
| **APIs** | Stream used as filter/param everywhere; no stream definition CRUD |
| **Flutter** | Stream column on class records; filters on allocation and student pages |
| **Providers** | `teacherAllocationsProvider`, `studentsProvider` |
| **RBAC** | Inherited from academics access |

**What works:** Multiple streams per class by convention (demo: A/B/C/D).  
**Disconnected:** `AdmissionOptions.streams = ['A','B','C','D']` hardcoded in `student_registration.dart`.  
**Placeholder:** Stream picklists not API-driven.

**Answer J — Multiple streams in one class?** **Yes** (string-based; no normalized entity).

---

### 5. Subject

| Layer | Finding |
|-------|---------|
| **Status** | **Complete** |
| **Database** | `academic_records` (`CURRICULUM_SUBJECT`, `SUBJECT_ASSIGNMENT`); legacy catalog `subjects` |
| **APIs** | `/api/v1/academics/curriculum/subjects`, `.../assignments`, `.../coverage`; legacy `/api/v1/academics/subjects` |
| **Flutter** | `/academics/subjects` (hub tab) + `/academics/curriculum` (`curriculum_management_page.dart`) |
| **Providers** | `curriculumSubjectsProvider`, `subjectAssignmentsProvider` |
| **RBAC** | `canManageAcademics` for write |

**What works:** Curriculum CRUD, subject assignments, coverage report.  
**Disconnected:** Two subject catalogs (hub tab vs curriculum page) — unclear single source of truth in UI.

---

### 6. Teacher Allocation

| Layer | Finding |
|-------|---------|
| **Status** | **Complete** |
| **Database** | `academic_records` (`TEACHER_ALLOCATION`); `staff_subject_assignments`; `teacher_subject_qualifications`, `teacher_workload_summary`, `allocation_audit` (migration `034`) |
| **APIs** | Full suite under `/api/v1/academics/teachers/*` + HR `/api/v1/hr/employees/{id}/teacher-qualifications` |
| **Flutter** | `teacher_allocation_page.dart` (Teacher Allocation Center) |
| **Providers** | `teacherAllocationsProvider` (client-side filters; server supports query params) |
| **RBAC** | `canManageAcademics` for create; `canAccessAcademics` for read |

**What works:** Qualification validation, workload limits, duplicate detection, audit log, timetable sync, `SubjectAssignment` creation on allocate.  
**Connected:** HR qualifications → allocation validate; Student 360 subject teachers panel; marks authorization (see Q A).  
**Real data:** MySQL `academic_records` + qualification tables when enabled.

---

### 7. Timetable

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | Engine: `timetables`, `timetable_entries`, `timetable_subject_requirements`, etc. (migration `012`). Builder: `academic_records` `TIMETABLE_SLOT`. Legacy catalog `timetables`. |
| **APIs** | Engine: `/api/v1/timetables/*`. Builder: `/api/v1/academics/timetable-slots/*`. Legacy: `/api/v1/academics/timetables` |
| **Flutter** | `timetable_engine_hub_page.dart`, `timetable_builder_page.dart`, hub tab, parent/teacher schedule views |
| **Providers** | `timetableSlotsProvider`, `timetableDashboardProvider`, `subjectTeacherTimetableProvider`, etc. |
| **RBAC** | `canManageAcademics` for publish/approve; teachers read own schedule |

**What works:** Full timetable engine with clash detection; allocation sync to requirements.  
**Disconnected:** Two timetable systems (legacy slots vs engine) with different entry points in UI.  
**Real data:** Engine tables in MySQL; legacy paths may use catalog JSON.

---

### 8. Attendance

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `attendance_records` exists in `init.sql` but **not wired** to teacher flows |
| **APIs** | AM aggregate: `/api/v1/academics/attendance`. CT per-student: `/api/v1/class-teacher/attendance`. ST: `/api/v1/subject-teacher/attendance`. Parent: `/api/v1/parent/children/{id}/attendance` |
| **Flutter** | `attendance_register_page.dart`, `class_teacher_attendance_page.dart`, `subject_teacher_attendance_page.dart`, `/parent/attendance` |
| **Providers** | Role-specific repos; Student 360 aggregates catalog attendance |
| **RBAC** | `canMarkAttendance` → academics roles; class/subject teacher scoped |

**What works:** Class teacher and subject teacher can save per-student attendance to their record stores.  
**Disconnected:** AM register saves **aggregate counts only**; parent attendance history returns **empty stub**; `attendance_records` table unused.  
**Placeholder:** Parent `_attendanceHistory()` → `[]`.

---

### 9. Assessment

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `subject_teacher_records` (`ASSESSMENT`); `academic_records` (`EXAMINATION`, `EXAM_SCHEDULE`) |
| **APIs** | ST: `GET/POST /api/v1/subject-teacher/assessments`. AM: `/api/v1/academics/examinations-setup` |
| **Flutter** | `subject_teacher_assessments_page.dart` (list only); `examinations_management_page.dart` |
| **Providers** | `subjectTeacherAssessmentsProvider`, `examinationsProvider` |
| **RBAC** | Subject teacher for ST routes; `canManageAcademics` for examination setup |

**What works:** Assessment list and save via API.  
**Disconnected:** No Flutter create/edit assessment UI; exam schedule generation uses **hardcoded subject list** `['Mathematics', 'Physics', 'Chemistry', 'English']`; assessments have no `subject` field (class/stream only).  
**Placeholder:** `generateExamSchedule` subjects; ST analytics uses static grade distribution.

---

### 10. Marks Entry

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `subject_teacher_records` (`MARK_ENTRY`) — separate from `academic_records` `MARK_SHEET` |
| **APIs** | `GET/POST /api/v1/subject-teacher/marks`, `POST .../marks/{assessmentId}/submit` |
| **Flutter** | `subject_teacher_marks_page.dart` |
| **Providers** | `subjectTeacherMarksProvider`, `subjectTeacherAssessmentsProvider` |
| **RBAC** | `canAccessSubjectTeacher`; allocation check in service layer |

**What works:** Per-student mark entry, submit sets status `SUBMITTED` in subject-teacher store.  
**Connected:** Teacher allocation workflow validates on save/submit (`_assertMarksAllocation` → `isTeacherAllocatedForMarks`).  
**Disconnected:** Submit does **not** create `MarkSheet` with status `AM_PENDING` in academic structure store.  
**Placeholder:** Default `_assessmentId = 'asm-1'` in marks page until user selects assessment.

**Answer A — Can a teacher enter marks only for allocated subjects?**  
**Yes, when `USE_MYSQL_REPOSITORIES=true` and `academicRepoFactory` is wired (production server config).**  
Enforcement: teacher `fullName` + staff subject assignment class/stream + active `TEACHER_ALLOCATION` match.  
**Caveats:** Skipped if `assessmentId` empty on save; assessment model has no subject field — match is via assignment loop for class/stream; teacher name must match allocation `teacherName` exactly.

---

### 11. Marks Approval

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `academic_records` (`MARK_SHEET`) with `status` column |
| **APIs** | `GET /api/v1/academics/marks/pending-approval`, `GET /api/v1/academics/marks`, `POST .../{id}/approve|reject|lock` — **no POST to create/submit mark sheets** |
| **Flutter** | `marks_approval_page.dart` |
| **Providers** | `pendingMarkApprovalsProvider` |
| **RBAC** | `canManageAcademics` for approve/reject/lock; `canAccessAcademics` for list |

**What works:** Approve requires `AM_PENDING`; reject/lock state machine; audit on actions; communication center surfaces pending sheets.  
**Disconnected:** **No bridge** from subject-teacher `SUBMITTED` marks → `AM_PENDING` mark sheets. HOD stage referenced (`HOD_APPROVED` in dashboard metrics) but **no HOD approval endpoint**.  
**Placeholder:** In-memory `_markSheets` starts empty unless manually seeded.

**Answer B — Can Academic Master approve marks?**  
**API yes; workflow incomplete.** Approval logic is real (`approveMarks`, `rejectMarks`, `lockMarks`) but the approval queue is empty in normal operation because nothing ingests teacher submissions.

---

### 12. Grade Calculation

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `academic_records` (`GRADING_SCHEME`, `RESULT_BUNDLE`) |
| **APIs** | `/api/v1/academics/grading-schemes`, `POST /api/v1/academics/results/generate`, `GET .../results`, `/api/v1/academics/analytics/overview` |
| **Flutter** | `grading_schemes_page.dart`, `result_processing_page.dart`, `academic_analytics_page.dart` |
| **Providers** | `gradingSchemesProvider`, `resultsProvider`, `analyticsOverviewProvider` |
| **RBAC** | `canManageAcademics` for generate; `canAccessAcademics` for read |

**What works:** `generateResults` aggregates approved/locked mark sheets, computes average, assigns grade from `grade-default` scheme, **sorts and assigns class position 1..n**, saves `ResultBundle`.  
**Disconnected:** Cannot run without approved mark sheets. Analytics `subjectAnalysis` uses **hardcoded** subject averages.  
**Real data:** Results and schemes persist to `academic_records` when generated.

**Answer D — Can class positions/rankings be calculated?**  
**Yes, in `generateResults` and `analyticsOverview` (`classRankings`).** Depends on approved mark sheets and result bundle generation.

---

### 13. Report Cards

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | `academic_records` (`REPORT_CARD`) |
| **APIs** | `GET/POST /api/v1/academics/report-cards`, `POST .../generate`, `POST .../{id}/publish` |
| **Flutter** | `report_cards_page.dart`; CT `class_teacher_remarks_page.dart` |
| **Providers** | `reportCardsProvider`, `classTeacherRemarksProvider` |
| **RBAC** | `canManageAcademics` for generate/publish |

**What works:** Generate from latest `ResultBundle`; publish sets status; printing officer queue exists.  
**Disconnected:** Class teacher remarks stored in catalog — **not merged** into report card generation. No student-scoped historical API. No PDF viewer in Flutter.  
**Placeholder:** `attendancePercent: 94` hardcoded; `conductRating` derived from average threshold only.

**Answer C — Can report cards be generated from approved marks?**  
**Designed yes:** approved mark sheets → `generateResults` → `generateReportCards`.  
**In practice broken** without mark sheet intake. Chain works only if mark sheets are manually created/seeded.

**Answer H — Can historical report cards be viewed after promotion?**  
**Partial storage only.** Report cards persist in `academic_records` but there is no student history API, no enrollment-year archive, and `transferStudent` does not snapshot academics. UI has no per-student historical report card viewer.

---

### 14. Promotion

| Layer | Finding |
|-------|---------|
| **Status** | **Partial** |
| **Database** | **Two disconnected models:** catalog `class-teacher-promotions` (`PromotionRecommendation`); `academic_records` `PROMOTION` (`PromotionCandidate`) |
| **APIs** | CT: `GET/POST /api/v1/class-teacher/promotions`. AM: `GET /api/v1/academics/promotions/pending`, `POST .../{id}/approve|repeat`. Student: `POST /api/v1/students/{id}/transfer` |
| **Flutter** | `promotions_page.dart`, `class_teacher_promotions_page.dart` |
| **Providers** | `pendingPromotionsProvider`, `classTeacherPromotionsProvider` |
| **RBAC** | CT: `canAccessClassTeacher`; AM: `canManageAcademics` |

**What works:** Class teacher creates recommendations; Academic Master approves/repeat on `PromotionCandidate` records.  
**Disconnected:** No bridge CT recommendations → `PromotionCandidate`. `approvePromotion` sets status only — **does not update** `students.class_name` or stream.  
**Manual path:** `transferStudent` changes class/stream but is not invoked by promotion approval.

**Answer E — Can promotions move students to the next class?**  
**No end-to-end.** Approval is a status flag only; no automatic class advancement or graduation workflow execution.

---

### 15. Alumni / Graduated Status

| Layer | Finding |
|-------|---------|
| **Status** | **Missing** |
| **Database** | No `alumni` table. `students.studentStatus = 'GRADUATED'` via registration JSON / `PATCH` |
| **APIs** | `PATCH /api/v1/students/{id}` with `studentStatus: GRADUATED`; automation trigger `STUDENT_GRADUATED` in rules model |
| **Flutter** | **None** — no alumni module, route, provider, or screen |
| **Providers** | None |
| **RBAC** | `canManageStudents` for status change |

**What works:** Terminal status can be set manually on student record.  
**Missing:** Alumni registry, graduation ceremony workflow, historical academic archive, parent/Student 360 alumni view.

---

## Specific verification (A–J)

| ID | Question | Verdict | Evidence |
|----|----------|---------|----------|
| **A** | Teacher marks only for allocated subjects? | **Yes (partial enforcement)** | `subject_teacher_service.dart` `_assertMarksAllocation` + `isTeacherAllocatedForMarks` |
| **B** | Academic Master approve marks? | **Partial** | Approve API exists; no submission → `AM_PENDING` pipeline |
| **C** | Report cards from approved marks? | **Partial** | Chain designed; broken without mark sheet intake |
| **D** | Class positions/rankings? | **Yes (conditional)** | `generateResults` position assignment; `analyticsOverview.classRankings` |
| **E** | Promotions move students to next class? | **No** | `approvePromotion` status-only; no `transferStudent` hook |
| **F** | Parents view results? | **No (stubbed)** | `parent_service.dart` `_recentResults` / `_reportCards` return `[]` |
| **G** | Student 360 academic history? | **Partial** | Attendance + subject teachers yes; marks/results placeholder text |
| **H** | Historical report cards after promotion? | **No** | No archive API or student-scoped history UI |
| **I** | Multiple terms per academic year? | **Yes** | Embedded terms in `AcademicYear`; term CRUD APIs |
| **J** | Multiple streams per class? | **Yes** | String-based `streamName` on students/assignments |

---

## RBAC permissions matrix (academic lifecycle)

| Action | Roles (server `rbac_service.dart`) |
|--------|-------------------------------------|
| Manage academic structure (years, grading, allocations, approve marks) | `academicMaster`, operational leads (`headmaster`, `schoolDirector`, `superAdmin`) |
| Access academics (read marks, results, report cards) | Above + `classTeacher`, `subjectTeacher`, `teacher` |
| Subject teacher marks entry | `subjectTeacher` (`canAccessSubjectTeacher`) |
| Class teacher attendance / promotions / remarks | `classTeacher`, `teacher` (`canAccessClassTeacher`) |
| Assign students to class/stream | `canAssignAcademicStudents` → `canManageAcademics` |
| Parent view child academics | `parent` (`canAccessParent`) — API stubbed |
| Platform school structure config | `superAdmin` (`canManagePlatformSchools`) |
| Printing report cards | `printingOfficer` — queue only; no report-card fetch integration |

**Gap:** HOD marks approval referenced in dashboard metrics (`HOD_APPROVED`) but no RBAC route or service method implements HOD workflow.

---

## Student 360 integration

**Files:** `student_360_repository.dart`, `student_360_provider.dart`, `student_360_sections.dart`, route `/students/:studentId`

| Data domain | Status | Source |
|-------------|--------|--------|
| Attendance summary/trend | **Connected** | `GET /api/v1/academics/attendance` (client-filtered) |
| Subject teachers | **Connected** | `GET /api/v1/academics/classes/subject-teachers` |
| Marks / exam results | **Missing** | Placeholder: "Open the Academics module..." |
| Report cards | **Missing** | No API aggregation |
| Promotion history | **Missing** | Not in snapshot |
| Grading / position | **Missing** | Not in snapshot |

**Readiness:** **42 / 100** for academic depth on Student 360.

---

## Teacher dashboard integration

### Subject Teacher (`/subject-teacher`)

| Feature | Status | API |
|---------|--------|-----|
| Dashboard KPIs | Connected | `GET /api/v1/dashboard/subject-teacher` |
| Assignments / timetable | Connected | `/api/v1/subject-teacher/assignments`, `.../timetable` |
| Assessments | Partial | List only in UI |
| Marks entry / submit | Connected | `/api/v1/subject-teacher/marks*` |
| Analytics | Partial | `analytics()` returns **hardcoded** pass/fail rates |
| Link to AM approval | **Disconnected** | Submit does not surface in AM queue |

### Class Teacher (`/class-teacher`)

| Feature | Status | API |
|---------|--------|-----|
| Dashboard KPIs | Connected | `GET /api/v1/dashboard/class-teacher` |
| Attendance | Connected | `/api/v1/class-teacher/attendance` |
| Academic monitoring | Partial | View-only KPIs from dashboard; no marks drill-down |
| Promotions | Connected (create) | `/api/v1/class-teacher/promotions` — not bridged to AM candidates |
| Remarks | Connected | Catalog remarks — not merged into report cards |

### Academic Master (`/academic-master`)

| Feature | Status | API |
|---------|--------|-----|
| Dashboard | Connected | `GET /api/v1/dashboard/academic-master` |
| 15-module hub | Connected | Full academics route map |
| Marks approval queue | UI complete | Often empty without intake bridge |
| Result / report card generation | Connected | Requires upstream data |

---

## Parent portal integration

| Screen | Route | Provider | Backend status |
|--------|-------|----------|----------------|
| Dashboard (results KPI) | Parent dashboard | `parentDashboardProvider` | Dashboard API may show KPIs |
| Academics & results | `/parent/academics` | `parentAcademicsProvider` | **Stub:** `currentAverage: 0`, empty results/report cards |
| Attendance | `/parent/attendance` | `parentAttendanceProvider` | **Stub:** empty history |
| Timetable | `/parent/timetable` | Engine schedule providers | Connected when timetable published |

**Flutter:** `ParentAcademicsPage` renders API response correctly but shows "No published results" because backend returns empty arrays.

**Readiness:** **35 / 100** for academic results visibility.

---

## Data source classification

| Store | Used for | MySQL when enabled | Placeholder / in-memory risk |
|-------|----------|-------------------|------------------------------|
| `academic_records` | Years, terms, grading, allocations, mark sheets, results, report cards, promotions | Yes | Empty mark sheets without intake |
| `subject_teacher_records` | ST assessments, marks, attendance, materials | Yes | Isolated from mark sheets |
| `erp_catalog_records` | Legacy classes, subjects, timetables, CT promotions/remarks | Yes | Parallel to structured stack |
| `staff_subject_assignments` | Subject teacher scope | Yes | Must align with allocation names |
| `attendance_records` | Defined in schema | Table exists | **Unused** by live flows |
| `school_class_levels` | Class band definitions | Yes | Real |
| Parent service helpers | Parent academics/attendance | N/A | **Always stub** |

**Toggle:** `USE_MYSQL_REPOSITORIES=true` in `school_erp_server/.env` — production path uses MySQL; test harness defaults to in-memory.

---

## Top academic risks

| Priority | Risk | Impact |
|----------|------|--------|
| **P0** | **Marks pipeline bridge missing** | Teacher submissions never reach AM approval; results/report cards/parent views empty |
| **P0** | **Dual academic stacks** (structured vs catalog) | Data inconsistency across classes, subjects, timetables, attendance |
| **P1** | **Promotion approval does not move students** | Approved promotions have no effect on enrollment |
| **P1** | **Parent academics stubbed** | Parents cannot see results despite UI and routes existing |
| **P1** | **Student 360 academics incomplete** | Registrars cannot see unified academic history on student record |
| **P2** | **HOD approval stage orphaned** | Dashboard expects `HOD_APPROVED`; no API implements it |
| **P2** | **Report card placeholder fields** | Fixed 94% attendance; remarks not integrated |
| **P2** | **Assessment lacks subject field** | Weak coupling between assessment, allocation, and marks auth |
| **P3** | **Alumni module absent** | No graduation lifecycle closure |
| **P3** | **Stream hardcoding** | Admission/allocation may drift from live class structure |

---

## Missing integrations (priority order)

1. **Subject-teacher mark submit → `MarkSheet` (`AM_PENDING`)** — single highest-value bridge
2. **Optional HOD approval stage** — or remove `HOD_APPROVED` from metrics/docs
3. **`ParentService.academics`** → read `ResultBundle` + published `ReportCard` by `studentId`
4. **Student 360** → aggregate marks, results, report cards, promotion history per student
5. **Class-teacher `PromotionRecommendation` → `PromotionCandidate`** — unified promotion queue
6. **`approvePromotion` → `transferStudent` / `GRADUATED` status** — execute approved moves
7. **Class-teacher remarks → report card generation** — merge conduct/remarks
8. **Attendance unification** — route CT/ST attendance to `attendance_records` or single analytics model
9. **Assessment `subject` field** — tighten marks authorization and exam linkage
10. **Timetable consolidation** — deprecate legacy slots or sync with engine
11. **Alumni registry** — post-graduation archive and read-only academic history
12. **Historical report cards API** — `GET /api/v1/students/{id}/academic-history`

---

## End-to-end workflow score breakdown

| Chain segment | Score | Notes |
|---------------|------:|-------|
| Year → Term → Class → Stream → Subject | **82** | Structure mostly real; stream/term UI weak |
| Subject → Teacher Allocation → Timetable | **88** | Phase 11A strong; dual timetable caveat |
| Allocation → Marks entry authorization | **80** | Enforced on save/submit |
| Assessment → Marks → Approval | **35** | **Critical break** — no sheet intake |
| Approval → Results → Rankings | **75** | Logic sound; input missing |
| Results → Report cards → Publish | **65** | Placeholder fields; no parent feed |
| Report cards → Parent portal | **20** | Backend stub |
| Results → Promotion → Class move | **30** | Approval without execution |
| Promotion → Alumni | **15** | Manual status only |
| Student 360 full academic history | **40** | Partial panels only |

**Weighted end-to-end score: 54 / 100**

---

## Recommended closure sequence (for future implementation)

1. Implement **mark sheet ingestion** on subject-teacher submit (map assessment + marks → `MarkSheet` with `AM_PENDING`)
2. Wire **parent academics** and **Student 360** to results/report card repositories
3. Execute **promotion approval** via student transfer + optional graduation status
4. Unify **attendance** persistence and parent history
5. Add **alumni** module with immutable academic archive per enrollment period

---

## Key reference files

| Area | Path |
|------|------|
| Academic structure API | `school_erp_server/lib/src/http/academic_structure_routes.dart` |
| Academic structure service | `school_erp_server/lib/src/services/academic_structure_service.dart` |
| Subject teacher marks + auth | `school_erp_server/lib/src/services/subject_teacher_service.dart` |
| Teacher allocation workflow | `school_erp_server/lib/src/services/teacher_allocation_workflow_service.dart` |
| Parent stub | `school_erp_server/lib/src/services/parent_service.dart` |
| MySQL academic records | `school_erp_server/sql/migrations/019_academic_structure.sql` |
| Subject teacher records | `school_erp_server/sql/migrations/020_subject_teacher_records.sql` |
| Flutter academics hub | `school_erp_app/lib/src/features/academics/presentation/academics_hub_page.dart` |
| Flutter providers | `school_erp_app/lib/src/features/academics/providers/academic_structure_provider.dart` |
| Student 360 | `school_erp_app/lib/src/features/students/data/student_360_repository.dart` |
| RBAC | `school_erp_server/lib/src/services/rbac_service.dart` |

---

## Conclusion

The platform delivers **enterprise-grade academic structure and teacher allocation** (92/100) with real MySQL persistence, but the **outcomes chain** (marks → approval → results → report cards → parent/Student 360) remains **disconnected** (≈35–55/100 per stage). Closing the mark-sheet ingestion bridge is the single action that unlocks the largest portion of documented academic workflow value.

**Overall academic lifecycle readiness: 54 / 100 — Partial, not production-closed.**
