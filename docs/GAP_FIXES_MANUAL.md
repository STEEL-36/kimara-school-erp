# Manual steps for locked files

Most items below are **already applied** in the repo. Use this file only if your local copy diverges.

## Already done (verify locally)

| Item | Status |
|------|--------|
| `pubspec.yaml` — no Serverpod deps | Done |
| `Dockerfile` — no baked `.env` | Done |
| `docker-compose.yml` — `API_BASE_URL`, DB env, healthchecks, migration mount | Done |
| `sql/initdb/04-run-migrations.sh` — applies `sql/migrations/*.sql` on fresh MySQL volume | Done |
| CI — finance, attendance, admissions E2E | Done |
| `.env.example` SMTP placeholders | Done |

## Still manual for production

1. Copy `school_erp_server/.env.example` → `.env` and set strong `JWT_SECRET`, DB credentials, SMTP, M-Pesa.
2. Fresh Docker volume: migrations run automatically via `04-run-migrations.sh`. **Existing** volumes: run `scripts/apply-migrations.ps1` (Windows) or `scripts/apply-migrations.sh`.
3. Set `USE_MYSQL_REPOSITORIES=true` in `.env` for MySQL-backed repos (compose sets this for the server service).
4. Live M-Pesa Daraja keys and SMTP — not committed.

## If files are locked locally

### `school_erp_server/pubspec.yaml`

Remove unused Serverpod dependencies if still present:

```yaml
# Delete these lines under dependencies:
  serverpod: ^2.1.0
  serverpod_auth_server: ^2.1.0
```

Then run: `dart pub get` in `school_erp_server`.

### `school_erp_server/Dockerfile`

Do not bake secrets — remove if present:

```
COPY --from=build /app/.env /app/.env
```

Use `env_file` in docker-compose or runtime `-e` flags instead.
