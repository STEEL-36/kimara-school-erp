# Deployment Guide — RC1

## Prerequisites

- Docker 24+ (optional, for compose stack)
- MySQL 8.4+
- Dart SDK 3.4+ (server)
- Flutter 3.22+ (client)
- Reverse proxy with TLS (production)

## Local development

```powershell
# MySQL on port 3307 (see docker-compose)
docker compose up -d mysql

# Server
cd school_erp_server
cp .env.example .env
# Set JWT_SECRET (32+ chars), USE_MYSQL_REPOSITORIES=true
dart run bin/main.dart

# Flutter web
cd school_erp_app
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

## Production server

1. Copy `school_erp_server/.env.production.example` → `.env`
2. Set `APP_ENV=production`, strong `JWT_SECRET`, `DB_*`, `CORS_ALLOWED_ORIGINS`
3. Apply migrations: `.\scripts\apply-migrations.ps1`
4. Run server behind reverse proxy (port 8080 internal)

## Production Flutter web

```bash
flutter build web --release \
  --dart-define=API_BASE_URL=https://api.yourschool.tz
```

Serve `build/web` via nginx or CDN. Ensure CORS includes your web origin.

## Docker compose (development)

```powershell
docker compose up --build
# API: :8080, Web: :8090, MySQL: :3307
```

**RC1 note:** Update Dockerfiles per [DEPLOYMENT_READINESS_REPORT.md](DEPLOYMENT_READINESS_REPORT.md) before production compose.

## Health checks

```bash
curl -f http://localhost:8080/health/ready
```

Load balancer should use `/health/live` for liveness, `/health/ready` for readiness.

## Security checklist

- [ ] `AUTH_ALLOW_USERID_LOGIN=false`
- [ ] `USE_MYSQL_REPOSITORIES=true`
- [ ] JWT secret ≥32 characters
- [ ] CORS allow-list (no `*`)
- [ ] TLS terminated at proxy
- [ ] MySQL not publicly exposed
- [ ] SMTP configured for notifications
- [ ] M-Pesa sandbox disabled for live fees

## Related

- [DEPLOYMENT_VALIDATION.md](DEPLOYMENT_VALIDATION.md)
- [RECOVERY.md](RECOVERY.md)
- [DEPLOYMENT_READINESS_REPORT.md](DEPLOYMENT_READINESS_REPORT.md)
