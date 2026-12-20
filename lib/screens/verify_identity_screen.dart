import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';
import '../widgets/ui.dart';

/// KYC onboarding: name, national ID and two photos raise the sending limits.
/// The check is simulated; a real build would call a KYC provider.
class VerifyIdentityScreen extends StatefulWidget {
  const VerifyIdentityScreen({super.key, this.prefill = false});

  /// Fills the form with sample details (used by the demo link).
  final bool prefill;

  @override
  State<VerifyIdentityScreen> createState() => _VerifyIdentityScreenState();
}

class _VerifyIdentityScreenState extends State<VerifyIdentityScreen> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  bool _idPhoto = false;
  bool _selfie = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefill) {
      _name.text = 'Tendai Moyo';
      _id.text = '63-123456 A 12';
      _idPhoto = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final wallet = context.read<WalletProvider>();
    final ok = await wallet.verifyIdentity(fullName: _name.text, idNumber: _id.text, photosTaken: _idPhoto && _selfie);
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identity verified. Your limits are now higher.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final basic = WalletProvider.limits[KycLevel.basic]!;
    final verified = WalletProvider.limits[KycLevel.verified]!;
    String usd(int c) => Money.formatWithCurrency(c, 'USD');

    return GlassScaffold(
      appBar: AppBar(title: const Text('Verify identity')),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Why verify?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
                  const SizedBox(height: 10),
                  _LimitRow(label: 'Basic (now)', perTransfer: usd(basic.perTransfer), daily: usd(basic.daily), active: wallet.kycLevel == KycLevel.basic),
                  const SizedBox(height: 8),
                  _LimitRow(label: 'Verified', perTransfer: usd(verified.perTransfer), daily: usd(verified.daily), active: wallet.kycLevel == KycLevel.verified),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('kycName'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name on your ID', prefixIcon: Icon(Icons.badge_outlined)),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('kycId'),
              controller: _id,
              decoration: const InputDecoration(
                labelText: 'National ID number',
                hintText: '63-123456 A 12',
                prefixIcon: Icon(Icons.credit_card_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _PhotoTile(
                    icon: Icons.contact_mail_outlined,
                    label: 'Photo of ID',
                    done: _idPhoto,
                    onTap: () => setState(() => _idPhoto = true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PhotoTile(
                    icon: Icons.face_retouching_natural,
                    label: 'Selfie',
                    done: _selfie,
                    onTap: () => setState(() => _selfie = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Photos are simulated in this demo. A live app would capture them with the camera and send them to a KYC provider.',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
            if (wallet.error != null) ErrorText(wallet.error!),
            const SizedBox(height: 20),
            GradientButton(
              key: const Key('kycSubmit'),
              onPressed: wallet.loading ? null : _submit,
              child: wallet.loading ? const ButtonSpinner() : const Text('Verify me'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({required this.label, required this.perTransfer, required this.daily, required this.active});
  final String label;
  final String perTransfer;
  final String daily;
  final bool active;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(active ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18, color: active ? AppColors.mint : AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink))),
          Text('$perTransfer each, $daily a day', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
        ],
      );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.icon, required this.label, required this.done, required this.onTap});
  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: done ? AppColors.mint : AppColors.border, width: done ? 1.5 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(done ? Icons.check_circle_rounded : icon, color: done ? AppColors.mint : AppColors.ink, size: 32),
              const SizedBox(height: 8),
              Text(done ? '$label added' : 'Add $label', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
