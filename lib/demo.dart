import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/airtime_screen.dart';
import 'screens/dashboard_tab.dart';
import 'screens/move_money_screen.dart';
import 'screens/mukando_screen.dart';
import 'screens/pay_bills_screen.dart';
import 'screens/scheduled_screen.dart';
import 'screens/send_money_screen.dart';
import 'screens/verify_identity_screen.dart';
import 'state/auth_provider.dart';
import 'state/wallet_provider.dart';
import 'widgets/ui.dart';

/// Demo links, used to show and screenshot every page with sample data:
///   ?demo=1                      sign straight in with sample data (nothing is stored)
///   &tab=0..3                    open a tab (home, activity, insights, profile)
///   &screen=send|quote|ecocash|airtime|bills|move|mukando|scheduled|verify
///   &receipt=1                   open the receipt of the latest transfer
///   &lock=1                      show the lock screen
/// Without demo=1 the app uses the normal sign in and secure storage.
class DemoConfig {
  const DemoConfig(this.params);

  final Map<String, String> params;

  static DemoConfig fromUri(Uri uri) {
    final params = <String, String>{...uri.queryParameters};
    final q = uri.fragment.indexOf('?');
    if (q >= 0) params.addAll(Uri.splitQueryString(uri.fragment.substring(q + 1)));
    return DemoConfig(params);
  }

  bool get enabled => params['demo'] == '1';
  int get tab => int.tryParse(params['tab'] ?? '') ?? 0;
  String? get screen => params['screen'];
  bool get receipt => params['receipt'] == '1';
  bool get lock => params['lock'] == '1';

  static const email = 'tendai.moyo@example.com';
}

/// Opens the page asked for by a demo link once the home screen is up.
class DemoLauncher extends StatefulWidget {
  const DemoLauncher({super.key, required this.config, required this.child});

  final DemoConfig config;
  final Widget child;

  @override
  State<DemoLauncher> createState() => _DemoLauncherState();
}

class _DemoLauncherState extends State<DemoLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _launch());
  }

  void _launch() {
    if (!mounted || !widget.config.enabled) return;
    final c = widget.config;
    if (c.lock) {
      context.read<AuthProvider>().lock();
      return;
    }
    if (c.receipt) {
      final wallet = context.read<WalletProvider>();
      final sends = wallet.activities.where((a) => a.details.containsKey('They receive'));
      showReceipt(context, sends.isNotEmpty ? sends.first : wallet.activities.first);
      return;
    }
    final page = switch (c.screen) {
      'send' => const SendMoneyScreen(),
      'quote' => const SendMoneyScreen(
          prefill: (name: 'Thandeka Dube', phone: '+27821234567', amount: '150', currency: 'ZAR', autoQuote: true)),
      'ecocash' => const SendMoneyScreen(
          prefill: (name: 'Rudo Chikore', phone: '0772 123 456', amount: '80', currency: 'USD', autoQuote: true)),
      'airtime' => const AirtimeScreen(),
      'bills' => const PayBillsScreen(),
      'move' => const MoveMoneyScreen(),
      'mukando' => const MukandoScreen(),
      'scheduled' => const ScheduledScreen(),
      'verify' => const VerifyIdentityScreen(prefill: true),
      _ => null,
    };
    if (page != null) openPage(context, page);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
