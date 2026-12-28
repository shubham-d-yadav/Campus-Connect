# CampusConnect MySQL Backup & Restore Runbook

## 1. Automated / Manual Backup
Run `scripts/backup_mysql.sh` against your managed MySQL instance (**keep backups on the server or encrypted server storage only; never commit `.sql.gz` backups or credentials to Git, and never download production dumps to developer laptops**):

```bash
export MYSQL_HOST="your-mysql-host"
export MYSQL_PORT="3306"
export MYSQL_DB="campusconnect_db"
export MYSQL_USER="campusconnect_backup"
export MYSQL_PASSWORD="<secret>"
./scripts/backup_mysql.sh ./backups
```

This creates a consistent `--single-transaction` snapshot (`campusconnect_<UTC>.sql.gz`) and a `.sha256` checksum.

## 2. Restore Drill (Staging / Verification)
Always verify backups by restoring into a **separate** staging database before relying on them:

```bash
export MYSQL_DB="campusconnect_restore_drill"
./scripts/restore_mysql.sh ./backups/campusconnect_<UTC>.sql.gz
```

Verify row counts and Flyway migration history:

```sql
SELECT version, description, success FROM campusconnect_restore_drill.flyway_schema_history ORDER BY installed_rank;
SELECT COUNT(*) AS users_count FROM campusconnect_restore_drill.users;
SELECT COUNT(*) AS events_count FROM campusconnect_restore_drill.events;
SELECT COUNT(*) AS reg_count FROM campusconnect_restore_drill.registrations;
```

## 3. Recovery Objectives
- **RPO:** 24 hours (daily scheduled snapshot; configure managed MySQL point-in-time recovery for stricter RPO).
- **RTO:** < 15 minutes for database restore + Flyway validation on app startup.
- **Media:** Stored in S3-compatible object storage (`S3_BUCKET`); enable bucket versioning on the provider.
