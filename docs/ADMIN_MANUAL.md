# Administrator Manual

## Admin console (`/school-admin`)

Monitor tenant health, identity integrity, and governance queues.

- **Staff access** — Create accounts, assign roles, review MFA posture
- **Support access** — Assist staff with operational modules when authorized

## Settings center (`/settings`)

Central hub linking to:

- School & tenant settings → Admin console
- Academic, finance, boarding, transport, health modules
- Workflow policy & SLA → `/workflow/policy-settings`
- Security & compliance → `/audit`

## Compliance center (`/audit`)

- Filter by login, workflow, finance, student, role events
- Export CSV to clipboard
- Open module-specific audit trails (communication, automation, headmaster, director)

## Executive command center (`/executive`)

Available to administration, headmaster, and school director roles.

- Enrollment, attendance, finance, boarding KPIs
- Executive alerts and drill-down routes

## Workflow administration

- Configure SLA profiles and escalation matrix at **Workflow policy settings**
- Monitor open pipelines at **Workflow analytics**

## Deployment responsibilities

- Maintain production `.env` secrets
- Schedule daily MySQL backups
- Configure SMTP and payment gateway
- See [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
