import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/legal/legal_documents.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/api_config_provider.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/services/account_deletion_request_service.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Legal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'Open policy URL or local draft fallback',
            onTap: () => _openOrShowDraft(
              context,
              title: 'Privacy Policy',
              url: LegalDocuments.privacyPolicyUrl,
              fallback: LegalDocuments.privacyPolicyDraft,
            ),
          ),
          _tile(
            context,
            icon: Icons.description_outlined,
            title: 'Terms & Conditions',
            subtitle: 'Open terms URL or local draft fallback',
            onTap: () => _openOrShowDraft(
              context,
              title: 'Terms & Conditions',
              url: LegalDocuments.termsUrl,
              fallback: LegalDocuments.termsDraft,
            ),
          ),
          _tile(
            context,
            icon: Icons.delete_forever_outlined,
            title: 'Delete Account',
            subtitle: 'Submit a non-destructive deletion request',
            color: AppColors.error,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AccountDeletionRequestScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Future<void> _openOrShowDraft(
    BuildContext context, {
    required String title,
    required String url,
    required String fallback,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (launched) {
        return;
      }
    }

    if (!context.mounted) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _DraftLegalDocumentScreen(
          title: title,
          body: fallback,
        ),
      ),
    );
  }
}

class AccountDeletionRequestScreen extends ConsumerStatefulWidget {
  const AccountDeletionRequestScreen({super.key});

  @override
  ConsumerState<AccountDeletionRequestScreen> createState() =>
      _AccountDeletionRequestScreenState();
}

class _AccountDeletionRequestScreenState
    extends ConsumerState<AccountDeletionRequestScreen> {
  final _reasonCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Delete Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account deletion is serious',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.error,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Submitting this request does not immediately delete data. An authorized admin must review it. You may lose access, active work records may be removed or reviewed, and some records may be retained where legally required.',
                  style: TextStyle(height: 1.45, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonCtrl,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: 'Reason (optional)',
              hintText: 'Add any context for support review',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _isSubmitting || user == null ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.delete_forever_outlined),
            label: const Text('Submit Deletion Request'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final confirmed = await AppUtils.showConfirmDialog(
      context,
      title: 'Submit deletion request?',
      message:
          'This request may remove access after admin review. Active records may be removed or reviewed, and some records may be retained where legally required.',
      confirmText: 'Submit Request',
      isDangerous: true,
    );
    if (confirmed != true) {
      return;
    }
    if (!mounted) {
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      AppUtils.showSnackBar(
        context,
        'You must be signed in to request account deletion.',
        isError: true,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    late final AccountDeletionRequestResult result;
    try {
      result = await AccountDeletionRequestService(
        client: ref.read(apiClientProvider).client,
        canUseRemote: ref.read(apiConfigProvider).canUseRemote,
      ).submitRequest(
        reason: _reasonCtrl.text,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
    if (!mounted) {
      return;
    }
    if (result.submitted) {
      _reasonCtrl.clear();
    }
    AppUtils.showSnackBar(
      context,
      result.message,
      isError: !result.submitted && !result.duplicate,
    );
  }
}

class _DraftLegalDocumentScreen extends StatelessWidget {
  final String title;
  final String body;

  const _DraftLegalDocumentScreen({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          body,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
