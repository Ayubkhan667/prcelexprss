class LegalDocuments {
  static const privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '[PRIVACY_POLICY_URL]',
  );
  static const termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: '[TERMS_URL]',
  );
  static const accountDeletionUrl = String.fromEnvironment(
    'ACCOUNT_DELETION_URL',
    defaultValue: '[ACCOUNT_DELETION_URL]',
  );

  static const privacyPolicyDraft = '''
DRAFT - Owner review required before production release

[APP_NAME] Privacy Policy
Effective date: [EFFECTIVE_DATE]

This draft explains how [COMPANY_NAME] may collect and use data for the [APP_NAME] attendance and HR application.

Data collected may include account details, staff profile details, employment details, attendance data, location coordinates, Wi-Fi verification data, device identifiers, selfie attendance images, leave records, expenses, loans, salary records, KPI records, tasks, helpdesk messages, notifications, and audit logs.

The app uses this data for authentication, HR administration, attendance verification, payroll support, compliance review, support, notifications, security, and audit logging.

Firebase services currently referenced in the app include Firebase Core and Firebase Cloud Messaging. Account deletion requests are submitted through the authenticated Laravel backend. Analytics and Crashlytics are not currently configured in the inspected app code.

Users may request account deletion from the Legal screen. Some records may be retained where required by law, payroll, audit, fraud prevention, or dispute handling.

Contact: [PRIVACY_CONTACT_EMAIL]
''';

  static const termsDraft = '''
DRAFT - Owner review required before production release

[APP_NAME] Terms and Conditions
Effective date: [EFFECTIVE_DATE]

These draft terms govern use of the [APP_NAME] attendance and HR application by authorized users of [COMPANY_NAME].

Users are responsible for keeping account credentials secure and for submitting accurate attendance, leave, profile, task, expense, and support information.

[COMPANY_NAME] may review, moderate, suspend, or terminate access to protect security, prevent misuse, comply with policy, or meet legal obligations.

The app supports HR workflows and does not itself create employment, payroll, tax, legal, immigration, or regulatory advice. Owner review is required before production release.

Contact: [SUPPORT_EMAIL]
Privacy Policy: [PRIVACY_POLICY_URL]
Account Deletion: [ACCOUNT_DELETION_URL]
''';
}
