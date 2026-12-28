# Onboarding Wizard Guide

**Route:** `/onboarding`  
**Audience:** Implementation team + school administration

---

## Overview

The onboarding wizard is a **10-step guided checklist** linking to existing ERP modules. It does not create duplicate APIs — each step opens the real configuration screen.

---

## Steps

| Step | Title | Route | Action |
|------|-------|-------|--------|
| 1 | School profile | `/system-owner/schools/create` | Create tenant school record |
| 2 | Branding | `/settings` | Configure identity and modules |
| 3 | Academic year | `/academic-master` | Create and activate year |
| 4 | Classes | `/system-owner/schools/create` | Define levels and streams |
| 5 | Staff | `/school-admin/staff-accounts` | Provision staff logins |
| 6 | Parents | `/import` | CSV parent accounts |
| 7 | Students | `/students/batch` | Excel batch admission |
| 8 | Fees | `/import` | CSV fee structures |
| 9 | Verification | `/audit` | Review audit + UAT |
| 10 | Go live | `/executive` | Executive sign-off |

---

## Completion rules

- Check each step complete after verification
- All 10 steps must be checked before **Finish onboarding** enables
- Use **Next/Previous** or step chips to navigate

---

## Pilot timeline (suggested)

| Week | Steps |
|------|-------|
| 1 | 1–4 (structure) |
| 2 | 5–7 (people data) |
| 3 | 8–9 (finance + UAT) |
| 4 | 10 (go-live) |

---

## Related docs

- [DATA_IMPORT_GUIDE.md](DATA_IMPORT_GUIDE.md)
- [UAT_TEST_PACKS.md](UAT_TEST_PACKS.md)
- [PRODUCTION_GO_LIVE_CHECKLIST.md](PRODUCTION_GO_LIVE_CHECKLIST.md)
