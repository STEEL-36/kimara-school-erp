# Teacher Allocation Workflow

## Route

`/academics/teacher-allocation` (alias: `/academics/teachers`)

## Pipeline

```
HR Employee (active)
    ↓
Academic Office
    ↓
Assign Academic Unit (LOWER | SECONDARY)
    ↓
Assign Subject + Class + Stream
    ↓
Qualification check / workload validation
    ↓
Approval workflow
    ↓
ACTIVE allocation
    ↓
Feeds: Timetable · Attendance · Marks · Results · Student 360
```

## Rules

1. Teacher must exist in HR as active employee
2. Teacher belongs to **one** academic unit only
3. Cannot teach both LOWER and SECONDARY
4. Subject qualification enforced (`TeacherAllocationWorkflowService`)
5. Workload limits: periods/week, classes, streams (override with reason by Academic Master)

## API / services

- `TeacherAllocationWorkflowService` — qualification, workload, conflicts, bulk create
- `AcademicStructureService` — CRUD + analytics
- HR sync via `StaffAssignmentSync`

## Connected modules

| Module | Link |
|--------|------|
| Timetable | `syncTimetableRequirements` |
| Marks | `isTeacherAllocatedForMarks` |
| Attendance | class/stream scope from allocation |
| Student 360 | subject teachers per class |
