# Quick start (MySQL + app)

## Prerequisites

- Docker (for bundled MySQL) **or** your own MySQL 8+
- Dart SDK 3.x
- Flutter stable

## 1. One-time database setup

```bash
./scripts/bootstrap.sh          # deps + optional docker redis
./scripts/setup-mysql.sh        # starts MySQL on host port 3307, applies migrations
```

`setup-mysql.sh` skips payment migration `022` unless `INCLUDE_PAYMENTS=true`.

Docker uses **MySQL 8.0.36** (port **3307**). Migrations use standard MySQL syntax (no MariaDB-only `ADD COLUMN IF NOT EXISTS`).

If port **3307** is wrong for your machine, edit `school_erp_server/.env` (`DB_PORT`) and `docker-compose.yml` (`MYSQL_HOST_PORT`).

## 2. Create your user

| Account type | SQL file | Role |
|--------------|----------|------|
| **Platform System Owner** (onboard schools) | `sql/create-system-owner.example.sql` | `superAdmin` only |
| **School administrator** | `sql/create-admin.example.sql` | `superAdmin` + `administration` + one school |

See the file that matches what you need.

```bash
cd school_erp_server
dart run tool/hash_demo_password.dart   # edit tool first to set your password
mysql -h 127.0.0.1 -P 3307 -u school_erp_user -pschool_erp_pass school_erp < sql/create-admin.example.sql
```

Ensure `roles` exist (`sql/seed.sql` is applied on first Docker MySQL init). If you use an existing MySQL server, run `seed.sql` once manually.

## 3. Run the app

```bash
./scripts/start-all.sh
```

- API: http://127.0.0.1:8080  
- App: http://127.0.0.1:7357  

Verify: `curl -s http://127.0.0.1:8080/health` should include `"persistence":"mysql"`.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `address already in use` on 3306 | Default Docker mapping is **3307** — use `.env` as shipped |
| Docker daemon not running | `sudo systemctl start docker` then `./scripts/setup-mysql.sh` |
| Login fails | No admin row yet — complete step 2 |
| API can't reach DB | `DB_HOST=127.0.0.1` when API runs on host (not `mysql`) |
