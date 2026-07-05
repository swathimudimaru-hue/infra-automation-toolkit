# Infra Automation Toolkit

Handy automation scripts for day-to-day infrastructure and DevOps operations:
deployments, log housekeeping, backups, and reporting. Written to be simple,
dependency-light, and safe to schedule.

## Scripts

| Script | Purpose |
|--------|---------|
| `scripts/deploy_app.sh` | Pull latest artifact, deploy with backup + restart, auto-rollback on failure |
| `scripts/cleanup_logs.sh` | Rotate/prune old log files beyond a retention window |
| `scripts/db_backup.sh` | Timestamped database dump with retention pruning |
| `scripts/disk_usage_report.sh` | Top space-consuming directories under a path |
| `scripts/user_audit.sh` | Report interactive users and recent sudo activity |

## Usage

```bash
# Deploy an app artifact and restart its service
./scripts/deploy_app.sh --artifact /stage/app.war --target /opt/app --service myapp

# Remove log files older than 14 days under /var/log/myapp
./scripts/cleanup_logs.sh /var/log/myapp 14

# Back up a PostgreSQL database, keeping the last 7 dumps
./scripts/db_backup.sh mydb /backups/db 7

# Show the 15 biggest directories under /var
./scripts/disk_usage_report.sh /var 15

# Audit users and recent sudo usage
./scripts/user_audit.sh
```

## Design principles

- **Idempotent & safe**: back up before mutating, roll back on failure.
- **No heavy dependencies**: plain Bash + standard system tools.
- **Cron-friendly**: clear exit codes and log-friendly output.
