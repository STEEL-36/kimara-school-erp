# Operations Runbook

## System Administrator

### Daily
- Check `/health/ready` on monitoring dashboard
- Review backup job success
- Scan error logs for 5xx spikes

### Weekly
- Review disk usage (MySQL, backups)
- Verify SSL certificate expiry
- Patch OS security updates

### Monthly
- Restore drill on staging
- Rotate staging secrets
- Review `TOP_REMAINING_RISKS.md`

### Emergency
- API down → restart server container/process; check MySQL connectivity
- DB full → expand storage; purge old audit if policy allows
- JWT compromise → rotate `JWT_SECRET`; force re-login

---

## School Administrator

### Daily
- Monitor admin console health chip
- Review pending staff profile assignments
- Check compliance center for auth anomalies

### Weekly
- Staff access review
- Export audit CSV for records

### Monthly
- UAT regression on critical paths
- Parent account cleanup (leavers)

### Emergency
- Locked admin account → system owner reset
- Data error → stop imports; contact support with audit export

---

## Accounts Officer

### Daily
- Reconcile payments vs invoices
- Monitor fee defaulter reports

### Weekly
- Fee structure review per term
- Export collection report

### Monthly
- Billing run for new term
- Aging report to headmaster

---

## Academic Master

### Daily
- Attendance completion rate by class
- Pending marks approvals

### Weekly
- Examination calendar check
- Timetable conflict review

---

## Headmaster

### Daily
- Executive dashboard pending items
- Discipline escalations

### Weekly
- `/executive` review with leadership
- Admissions pipeline

---

## Support Engineer

### Daily
- Ticket queue; check connection banner reports
- Staging smoke after deployments

### On incident
1. Capture correlation ID from logs
2. Check `/health/ready`
3. Rollback release if post-deploy
4. Restore DB if data corruption

---

## Operations Team (Dello)

### Daily
- Pilot school uptime
- Backup verification

### Weekly
- Load test sample on staging
- Review go-live checklist progress

### Monthly
- Release planning
- Risk register update

### Emergency procedures
- **P1 outage:** Status page, rollback, director notification within 1h
- **Data breach:** Revoke tokens, audit export, legal notification per contract
