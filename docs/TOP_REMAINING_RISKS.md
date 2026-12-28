# Top Remaining Risks — RC1

Only **verified** risks still present in the codebase as of RC1.

---

## 1. Production secrets in Docker images (High)

**Risk:** `school_erp_server/Dockerfile` may still copy `.env` into the image layer.  
**Impact:** Credential leakage via image registry.  
**Mitigation:** Remove `.env` from Dockerfile; use runtime `env_file` / vault injection.

---

## 2. Flutter web Docker API URL (High)

**Risk:** Web container may default to `http://127.0.0.1:8080` if build arg missing.  
**Impact:** Frontend cannot reach API in containerized deployment.  
**Mitigation:** Build with `--dart-define=API_BASE_URL` and compose build args.

---

## 3. No automated CD pipeline (Medium)

**Risk:** Deployments are manual; human error in promotion.  
**Impact:** Configuration drift between environments.  
**Mitigation:** Add GitHub Actions deploy workflow with staged promotion.

---

## 4. Reporting format gaps (Medium)

**Risk:** "XLSX" and "PowerPoint" exports map to CSV/JSON slides on server.  
**Impact:** User expectation mismatch vs Fedena/PowerSchool.  
**Mitigation:** Label formats accurately in UI; implement real XLSX in post-RC phase.

---

## 5. Fragmented audit stores (Medium)

**Risk:** Central `audit_events` vs module-specific audit tables vs director catalog logs.  
**Impact:** Compliance officers may miss events without checking multiple screens.  
**Mitigation:** Compliance center links module trails; future unified query API.

---

## 6. Redis unused (Low)

**Risk:** Compose provisions Redis but server does not consume it.  
**Impact:** Unnecessary infrastructure cost/confusion.  
**Mitigation:** Remove from compose until pub/sub implemented.

---

## 7. Native mobile store readiness (Medium)

**Risk:** Platform folders and FCM production config incomplete.  
**Impact:** Cannot ship Play Store / App Store without additional setup.  
**Mitigation:** `flutter create`, signing, FCM keys before public mobile launch.

---

## 8. No offline write queue (Low)

**Risk:** Connection failures block mutations; no local queue.  
**Impact:** Field staff offline cannot submit forms.  
**Mitigation:** RC1 adds connection banner + retry; full offline is post-RC roadmap.

---

## 9. SMTP not configured by default (Medium)

**Risk:** Without SMTP, notifications log to stdout only.  
**Impact:** Parents/staff miss email alerts in production.  
**Mitigation:** Configure SMTP in production `.env` before go-live.

---

## 10. M-Pesa sandbox default (Medium)

**Risk:** `MPESA_SANDBOX` defaults true in dev configurations.  
**Impact:** Live fee collection fails if sandbox left enabled.  
**Mitigation:** Set `MPESA_SANDBOX=false` and live credentials in production.
