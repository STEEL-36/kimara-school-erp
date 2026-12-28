# School ERP API Contract (Current Scaffold)

Base URL: `http://localhost:8080`

## Authentication

- `POST /api/v1/auth/login`
  - body: `{ "email": "user@school.tz", "password": "..." }`
  - returns: access + refresh tokens
- `POST /api/v1/auth/refresh`
  - body: `{ "refreshToken": "<token>" }`
- `POST /api/v1/auth/logout`
  - body: `{ "refreshToken": "<token>" }`

## Workflow Core

- `POST /api/v1/workflow/requests`
  - headers: `x-role: parent`
  - body: `{ "requestId": "...", "workflowType": "boarding|medical|day_scholar", "studentId": "...", "requesterUserId": "..." }`
- `GET /api/v1/workflow/requests?stage=<stageName>`
  - headers: `x-role: <role>`
- `POST /api/v1/workflow/actions`
  - headers: `x-role`, `x-user-id`
  - body: `{ "requestId": "...", "workflowType": "...", "actionType": "REVIEW|RECOMMEND|ESCALATE|REJECT|FINAL_APPROVE", "notes": "..." }`
- `GET /api/v1/workflow/actions?requestId=<id>`
- `GET /api/v1/workflow/timeline?requestId=<id>`
- `GET /api/v1/workflow/routes?type=boarding|medical|day_scholar`

## Workflow Analytics & Automation

- `GET /api/v1/workflow/analytics`
- `GET /api/v1/workflow/analytics/trends?days=7&slaHours=48`
- `POST /api/v1/workflow/automation/scan-timeouts`
  - headers: `x-role` (admin/super-admin)
- `GET /api/v1/workflow/automation/events?limit=20`

## Workflow Settings

- `GET /api/v1/settings/sla-profiles`
- `PUT /api/v1/settings/sla-profiles`
- `GET /api/v1/settings/workflow-policy`
- `PUT /api/v1/settings/workflow-policy`

## Other Modules

- `GET /api/v1/students`
- `GET /api/v1/dashboard/admin`
- `GET /api/v1/finance/invoices`
- `POST /api/v1/finance/payments`
- `GET /api/v1/notifications/stream`
- `GET /api/v1/workflow/audit/export?requestId=<id>&format=json_rows|csv|pdf`

## Header Conventions

- `x-role`: role code (example: `administration`, `parent`, `teacher`)
- `x-user-id`: current actor ID (required for workflow actions)
- `Authorization: Bearer <accessToken>` supported by frontend interceptor
