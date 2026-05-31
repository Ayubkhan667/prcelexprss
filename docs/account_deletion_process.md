# Account Deletion Process

**DRAFT - Owner review required before production release**

Deletion request routes:

- `POST /api/account-deletion-requests`
- `GET /api/account-deletion-requests/me`
- `GET /api/admin/account-deletion-requests`
- `PATCH /api/admin/account-deletion-requests/{id}`

## 1. Submission Flow

Authenticated app users submit deletion requests through the Laravel Sanctum backend. The server, not the client, owns these fields:

- `user_id` from the authenticated Laravel user
- `status = pending`
- `source = in_app`
- `requested_at` from server time

Clients may submit only an optional `reason`. Duplicate active requests are rejected, and submissions are rate-limited.

## 2. Review Pending Requests

Authorized admins should review requests from the Laravel table:

`account_deletion_requests`

Use the linked Laravel `user_id` to identify the user account. Do not rely on any client-supplied identifier.

## 3. Records to Delete, Anonymize, or Retain

Review and decide whether to delete, anonymize, retain, or manually review records linked to the user, including:

- Staff/user profile records
- Attendance records
- Leave requests
- Expenses
- Loans
- Salary/payroll records
- Tasks
- KPI records
- Helpdesk tickets
- Notifications
- Audit logs
- Account deletion request record itself

Retain records where legally required for payroll, audit, security, fraud prevention, dispute resolution, or employment compliance.

## 4. Storage Files to Delete

Review storage files linked to the user, if present:

- Profile image
- CNIC or identity document files, if this feature is later enabled
- Attendance selfie files
- Listing media, if marketplace features are later enabled

The inspected app did not show marketplace listing media or CNIC image storage.

## 5. Admin Decision and Status Update

Admins may update request status through the backend review route. Allowed status progression is intentionally limited:

- `pending -> approved`, `rejected`, or `cancelled`
- `approved -> completed` or `cancelled`

Each review action should include an internal note when needed and should be audit logged.

## 6. Retain Legally Required Records

Before deletion, identify records that must be retained under applicable law in **[COUNTRY]**, such as payroll, attendance, tax, employment, fraud, audit, or dispute records.

## 7. Mark Request Completed

After processing, update the request row as an authorized admin:

- `status`: `completed`
- `reviewed_at`: server timestamp
- `reviewed_by`: authorized admin user ID
- `admin_note`: internal processing note, without secrets

## 8. Notify the User

Notify the user through the approved support channel using **[SUPPORT_EMAIL]** or another owner-approved contact method. Do not include private internal notes or security-sensitive details.
