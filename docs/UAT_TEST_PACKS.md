# User Acceptance Testing (UAT) Test Packs

**Version:** 1.0.0-rc1 → Pilot  
**Date:** 2026-06-08  
**Instructions:** Execute in staging with pilot school data. Mark **Pass/Fail** and add notes.

---

## Administration

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| ADM-01 | Admin login + MFA | Login as administration user; complete MFA if prompted | Dashboard loads; session active | | |
| ADM-02 | Staff account create | `/school-admin/staff-accounts` → Create staff | User created; temp password shown | | |
| ADM-03 | Settings center | Open `/settings` | All sections link to working routes | | |
| ADM-04 | Data import staff CSV | `/import` → Staff CSV → Import 3 rows | 3 accounts created; error report empty | | |
| ADM-05 | Compliance audit | `/audit` → Filter login events → Export CSV | Events listed; CSV copied | | |
| ADM-06 | RBAC denial | Login as parent; attempt `/school-admin` | Access denied or redirect | | |
| ADM-07 | Student batch import | `/students/batch` → Upload template xlsx | Created count matches valid rows | | |
| ADM-08 | Onboarding wizard | `/onboarding` → Complete all 10 steps | Checklist completable; routes open | | |

---

## Academic Master

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| AC-01 | Academic dashboard | Login as academic master | KPIs and command center visible | | |
| AC-02 | Academic year | Create/activate academic year | Active year shown on registers | | |
| AC-03 | Attendance register | Mark class attendance → Save | Register persists on refresh | | |
| AC-04 | Marks approval | Open marks approval queue | Pending sheets listed; approve works | | |
| AC-05 | Examination setup | Open examinations module | Exams list/manage without error | | |
| AC-06 | Timetable | View/build timetable | Schedule displays for classes | | |
| AC-07 | Mobile attendance | Phone: attendance register filters | Adaptive form; no overflow | | |

---

## Headmaster

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| HM-01 | Dashboard KPIs | Login as headmaster | Students, pass rate, attendance, pending | | |
| HM-02 | Executive center | `/executive` | Operations snapshot with alerts | | |
| HM-03 | Pending admissions | Open admissions queue | Pending items actionable | | |
| HM-04 | Discipline oversight | Open discipline module | Cases listed with status | | |
| HM-05 | Reports export | Headmaster reports → Export CSV | Content returned / clipboard | | |
| HM-06 | Audit trail | `/headmaster/audit` | Audit events visible | | |

---

## Accounts

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| FN-01 | Fee structures import | `/import` → Fee CSV (MySQL on) | Structures created | | |
| FN-02 | Invoice list | Accounts → Invoices | Student invoices listed | | |
| FN-03 | Payment registration | Record payment against invoice | Balance updates | | |
| FN-04 | Parent fee view | Login as parent → Fees | Balance matches accounts data | | |
| FN-05 | Finance RBAC | Non-accounts role → finance API | 403 forbidden | | |

---

## Teacher (Class / Subject)

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| TE-01 | Teacher dashboard | Login as class teacher | Class KPIs visible | | |
| TE-02 | Attendance | Mark own class register | Saves successfully | | |
| TE-03 | Workflow review | Approve leave at teacher stage | Stage advances | | |
| TE-04 | Student 360 | Open linked student | Tabs load identity, academics | | |
| TE-05 | Mobile workflow | Phone: workflow list + timeline | Readable cards; approve button works | | |

---

## Parent

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| PA-01 | Parent dashboard | Login as parent | Child KPIs, announcements | | |
| PA-02 | Child selector | Switch between children | Data updates per child | | |
| PA-03 | Attendance history | `/parent/attendance` | KPI + timeline cards | | |
| PA-04 | Fees | `/parent/fees` | Balance + payment history | | |
| PA-05 | Leave request | Submit leave via workflow | Request appears in parent leave | | |
| PA-06 | Messages | `/parent/messages` | Inbox loads | | |
| PA-07 | Mobile parent | Phone: full parent dashboard | No table overflow; timeline cards | | |

---

## Health Officer (School Nurse / Doctor)

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| HE-01 | Health dashboard | Login as school nurse | Clinic KPIs visible | | |
| HE-02 | Clinic visit log | Record/view visit | Visit in health module | | |
| HE-03 | Medication workflow | Process medical workflow stage | Stage advances with audit | | |
| HE-04 | Parent health view | Parent sees clinic visits | Read-only health records | | |

---

## Matron (Head Boarding / Boarding Guardian)

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| BO-01 | Boarding dashboard | Login as head boarding | Occupancy KPIs | | |
| BO-02 | Dorm occupancy | View dormitory list | Capacity vs occupied | | |
| BO-03 | Boarding leave | Approve boarding leave stage | Workflow progresses | | |
| BO-04 | Movement | Gate pass / movement records | Events auditable | | |

---

## Security Officer

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| SE-01 | Security dashboard | Login head security | Command center metrics | | |
| SE-02 | Gate clearance | Final workflow security stage | Clearance recorded | | |
| SE-03 | Visitor log | Security module lists | Entries searchable | | |

---

## Transport Manager (Head Driver)

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| TR-01 | Transport dashboard | Login head driver | Fleet/route KPIs | | |
| TR-02 | Route assignment | View routes and vehicles | Data consistent | | |
| TR-03 | Parent transport | Parent transport page | Route/pickup shown | | |

---

## School Director

| ID | Scenario | Steps | Expected result | Pass/Fail | Notes |
|----|----------|-------|-----------------|-----------|-------|
| SD-01 | Executive dashboard | Login school director | Enrollment, finance, alerts | | |
| SD-02 | Executive command | `/executive` | Full command center charts | | |
| SD-03 | Multi-school switch | Change active school (if applicable) | Analytics scoped to school | | |
| SD-04 | Reports export | Enterprise reporting → Export | File/clipboard content | | |
| SD-05 | Mobile executive | Phone dashboard | Mobile summary without modules depth | | |

---

## Sign-off

| Role | Tester | Date | Pass rate | Signature |
|------|--------|------|-----------|-----------|
| Administration | | | | |
| Academic Master | | | | |
| Headmaster | | | | |
| Accounts | | | | |
| Teacher | | | | |
| Parent | | | | |
| Health | | | | |
| Matron | | | | |
| Security | | | | |
| Transport | | | | |
| School Director | | | | |

**Pilot go-live requires ≥95% pass on critical paths (ADM-01, PA-01, TE-03, FN-03, HM-01, SD-01).**
