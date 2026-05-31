# Privacy Policy

**DRAFT - Owner review required before production release**

Effective date: **[EFFECTIVE_DATE]**  
App: **[APP_NAME]**  
Company: **[COMPANY_NAME]**  
Country: **[COUNTRY]**

## 1. Introduction

This draft Privacy Policy explains how **[COMPANY_NAME]** may collect, use, store, and share information when authorized users use **[APP_NAME]**, an attendance and HR management application.

This document uses placeholders where owner information is missing. Owner/legal review is required before production release.

## 2. Data Collected

Based on the inspected app code, the app may process:

- Account details: name, email address, phone number, role, status, device ID, profile image URL.
- Staff profile details: employee ID, title, department, branch, shift, job type, joining date, weekly off day, work timing, reporting details.
- Personal HR details: preferred name, first name, last name, date of birth, nationality, gender, marital status, personal email, work phone, personal address, about me, skills, social media, hobbies.
- Identity and employment documents metadata: ID card number, Civil ID, Civil ID expiry date, passport number, passport expiry date, passport status, sponsor name, passport submission/collection status.
- Attendance details: check-in/check-out times, attendance status, working hours, overtime, late minutes, early checkout, pause/break minutes, attendance notes.
- Location and verification details: branch location, check-in/check-out latitude and longitude, geofence status, Wi-Fi SSID used for verification, mock GPS flag, selfie check-in/check-out file URL/path, device identifier.
- HR operations: leave requests, expenses, loans, salary records, holidays, shift roster/swap data, helpdesk tickets, announcements, tasks, KPI records, audit logs, document alerts.
- Notification data: notification records and Firebase Cloud Messaging registration token if push notifications are enabled.
- Local app preferences: language, HR settings, backend URL, biometric sign-in preference, offline attendance queue.

The inspected app did not show marketplace listings, listing images, showroom data, spare-parts listings, property listings, offers, fraud reports, test-drive bookings, CNIC image uploads, Analytics, Crashlytics, App Check enforcement, or AI negotiation data collection.

## 3. Purpose of Data Usage

Data may be used to:

- Authenticate users and protect sessions.
- Manage staff profiles, HR records, attendance, leave, tasks, payroll support, expenses, loans, and KPI workflows.
- Verify attendance using location, Wi-Fi, selfie capture, device binding, and mock GPS checks.
- Send operational notifications.
- Provide support through helpdesk records.
- Maintain audit logs for administrative actions.
- Improve security, prevent misuse, and investigate disputes.
- Process account deletion requests.

## 4. Firebase Services Used

The inspected app references Firebase Core and Firebase Cloud Messaging. Account deletion requests are submitted through authenticated Laravel API routes, not through Firestore documents.

No Firebase Hosting deployment was performed by this preparation task.

## 5. Analytics and Crashlytics

The inspected app code does not currently include Firebase Analytics or Crashlytics packages. If Analytics or Crashlytics are added later, this policy must be updated before production release.

## 6. Notifications

If notifications are enabled, the app may process a Firebase Cloud Messaging registration token and notification records so users can receive HR, attendance, task, leave, salary, loan, overtime, or security notifications.

## 7. Identity-Verification Documents

The inspected app stores identity document metadata such as ID card number, Civil ID details, passport details, and document status fields. It did not show CNIC image-upload storage. If document image upload is enabled later, this policy must be updated.

## 8. Marketplace Listings and User-Generated Content

No marketplace listing module was found in the inspected app. User-generated content currently appears to include HR notes, helpdesk messages, task details, leave reasons, expenses, profile text, and audit-related comments.

## 9. Messages and Conversations

No buyer/seller messaging module was found. The inspected app includes helpdesk ticket messages and notification text.

## 10. AI Negotiation Feature

No AI negotiation feature or OpenAI client-side key was found in the inspected app code. If AI advice generation is added later, only the minimum required data should be sent server-side and this policy must be updated before release.

## 11. Data Sharing With Service Providers

Data may be shared with service providers used to operate the app, such as hosting, backend API, Firebase Cloud Messaging, storage, authentication/session infrastructure, and support tools. These providers should process data only as needed to provide services to **[COMPANY_NAME]**.

## 12. Data Retention

Data is retained for as long as needed for HR operations, attendance records, payroll support, audit, security, legal, dispute, or compliance purposes. Specific retention periods must be filled by the owner: **[DATA_RETENTION_PERIODS]**.

## 13. Security Measures

The app includes session authentication, device binding, scoped roles, location/Wi-Fi verification, mock GPS checks, backend rate limiting, audit logging, and ignored secret-file patterns. No security measure is perfect, and owner review is required before production release.

## 14. User Rights

Depending on applicable law in **[COUNTRY]**, users may have rights to access, correct, delete, restrict, or object to processing of personal data. Requests should be sent to **[PRIVACY_CONTACT_EMAIL]**.

## 15. Account Deletion

Users can request account deletion from the in-app Legal screen or through the public deletion information page:

**[ACCOUNT_DELETION_URL]**

Deletion is not automatic. Authorized administrators must review the request. Some records may be retained where legally required, including payroll, attendance, audit, security, fraud prevention, dispute, or compliance records.

## 16. Children and Age-Related Statement

**[APP_NAME]** is intended for authorized workplace/HR users and is not directed to children. Minimum age and workplace eligibility requirements must be confirmed by the owner for **[COUNTRY]**.

## 17. Policy Updates

**[COMPANY_NAME]** may update this policy from time to time. Updated versions should be published at **[PRIVACY_POLICY_URL]** with a revised effective date.

## 18. Contact Details

Privacy contact: **[PRIVACY_CONTACT_EMAIL]**  
Support contact: **[SUPPORT_EMAIL]**
