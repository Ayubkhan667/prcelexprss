# Database Backup Plan

**DRAFT — Owner review required before production use**

**Laravel database backup plan required. Do not execute any backup commands until all items below are confirmed by the owner.**

---

## Items Requiring Owner Confirmation

Before this plan can be finalized, the following must be confirmed:

| Item | Status |
|---|---|
| Database engine (MySQL / PostgreSQL / SQLite) | **Confirm with owner** |
| Production database host and port | **Confirm with owner** |
| Production database name | **Confirm with owner** |
| Backup destination (local path / S3 bucket / other cloud storage) | **Confirm with owner** |
| Backup bucket/folder name and region | **Confirm with owner** |
| Retention policy (number of days / copies to keep) | **Confirm with owner** |
| Access credentials (should be in server environment, not in this file) | **Confirm with owner** |
| Backup schedule (daily / hourly / etc.) | **Confirm with owner** |
| Authorized admin who runs or reviews backups | **Confirm with owner** |

---

## Scope of Data That Requires Backup

The PE Attendance HR app stores the following categories of data that must be included in backups:

- **Staff profiles** — personal details, employment information, document metadata
- **Attendance records** — check-in/out timestamps, location data, selfie file references, working hours
- **Uploaded attendance selfies and private HR documents** — stored under Laravel `storage/` or a cloud bucket; file backups must be handled separately from the database backup
- **Leave requests, approvals, and balances**
- **Payroll and salary records**
- **Loan records**
- **Expense claims**
- **Task records and KPI scores**
- **Shift rosters and swap requests**
- **Announcements and notifications**
- **Helpdesk tickets**
- **Audit logs**
- **Account deletion requests** stored in the Laravel `account_deletion_requests` table

> **Note on file storage:** Attendance selfies and any uploaded HR documents are stored as files (local `storage/` or cloud bucket), not in the database. These require a separate file/object backup process in addition to the database backup.

---

## Placeholder Backup Strategy

The following is a placeholder only. Commands must be reviewed and adapted by the owner before use.

### Laravel Database (MySQL example — adapt for actual engine)

```bash
# DO NOT RUN until database credentials, host, and destination are confirmed
mysqldump -h [DB_HOST] -u [DB_USER] -p[DB_PASSWORD] [DB_NAME] \
  > /path/to/backups/attendance_$(date +%Y-%m-%d).sql
```

### File Storage Backup

```bash
# Backup Laravel storage/ to a confirmed private destination
# DO NOT RUN until backup destination is confirmed
rsync -avz /path/to/laravel/storage/ [BACKUP_DESTINATION]/storage-$(date +%Y-%m-%d)/
```

---

## Access Control Requirements

- Backup files must be stored in a private, access-controlled location.
- Do not store backups in a public bucket or publicly accessible folder.
- Do not share backup files through public links.
- Backup credentials must be stored in server environment variables, not in source code or this document.

---

## Restore Test Requirement

- Restore tests must only be run against a non-production environment unless the owner explicitly approves a production restore.
- Confirm the target environment is safe before running any restore command.

---

*This document must be completed by the owner before production deployment. No backup command should be executed based on this placeholder alone.*
