import 'package:ecopay/demo.dart';
import 'package:ecopay/services/auth_service.dart';
import 'package:ecopay/services/exchange_rate_service.dart';
import 'package:ecopay/services/transfer_repository.dart';
import 'package:ecopay/state/auth_provider.dart';
import 'package:ecopay/state/wallet_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// EcoCash payouts (USD) need no exchange rate, so the rate service can be down.
WalletProvider wallet({int balance = 1000000, KycLevel level = KycLevel.basic}) => WalletProvider(
      rates: ExchangeRateService(client: MockClient((_) async => http.Response('down', 500))),
      repository: TransferRepository(startingBalanceCents: balance),
      withDemoData: false,
      kycLevel: level,
    );

class MemoryAuthService extends AuthService {
  String? _pin;

  @override
  Future<String?> restoreSession() async => null;

  @override
  Future<void> signIn({required String email, required String pin}) async => _pin = pin;

  @override
  Future<bool> verifyPin(String pin) async => pin == _pin;

  @override
  Future<void> signOut() async => _pin = null;
}

void main() {
  group('Sending limits', () {
    test('basic accounts cannot send more than the per transfer limit', () async {
      final w = wallet();
      await w.getQuote(sendCents: 30001, receiveCurrency: 'USD');
      expect(w.quote, isNull);
      expect(w.error, contains('per transfer'));
      expect(w.error, contains('Verify your identity'));
    });

    test('daily limit counts what was already sent today', () async {
      final w = wallet();
      for (var i = 0; i < 2; i++) {
        await w.getQuote(sendCents: 20000, receiveCurrency: 'USD');
        expect(await w.confirm(recipientName: 'Rudo Chikore', recipientPhone: '0772123456'), isNotNull);
      }
      expect(w.sentTodayCents, greaterThanOrEqualTo(40000));
      await w.getQuote(sendCents: 20000, receiveCurrency: 'USD');
      expect(w.quote, isNull);
      expect(w.error, contains('daily limit'));
    });

    test('verified accounts get higher limits', () async {
      final w = wallet(level: KycLevel.verified);
      await w.getQuote(sendCents: 150000, receiveCurrency: 'USD');
      expect(w.quote, isNotNull);
      expect(w.limitError(150000), isNull);
    });
  });

  group('Identity verification', () {
    test('accepts Zimbabwe national ID formats', () {
      expect(WalletProvider.isValidNationalId('63-123456 A 12'), isTrue);
      expect(WalletProvider.isValidNationalId('631234567B12'), isTrue);
      expect(WalletProvider.isValidNationalId('ABC123'), isFalse);
    });

    test('needs full name, valid ID and photos, then raises limits', () async {
      final w = wallet();
      expect(await w.verifyIdentity(fullName: 'Tendai', idNumber: '63-123456 A 12', photosTaken: true), isFalse);
      expect(w.error, contains('full name'));
      expect(await w.verifyIdentity(fullName: 'Tendai Moyo', idNumber: '12', photosTaken: true), isFalse);
      expect(await w.verifyIdentity(fullName: 'Tendai Moyo', idNumber: '63-123456 A 12', photosTaken: false), isFalse);
      expect(await w.verifyIdentity(fullName: 'Tendai Moyo', idNumber: '63-123456 A 12', photosTaken: true), isTrue);
      expect(w.kycLevel, KycLevel.verified);
      expect(w.perTransferLimitCents, WalletProvider.limits[KycLevel.verified]!.perTransfer);
    });
  });

  group('App lock', () {
    test('five wrong PINs end the session', () async {
      final auth = AuthProvider(MemoryAuthService());
      await auth.signIn('jay@example.com', '1234');
      auth.lock();
      for (var i = 0; i < AuthProvider.maxUnlockAttempts - 1; i++) {
        expect(await auth.unlock('0000'), isFalse);
        expect(auth.status, AuthStatus.signedIn);
      }
      expect(auth.lockError, contains('1 try left'));
      expect(await auth.unlock('0000'), isFalse);
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.error, contains('Too many wrong PINs'));
    });

    test('the right PIN resets the counter', () async {
      final auth = AuthProvider(MemoryAuthService());
      await auth.signIn('jay@example.com', '1234');
      auth.lock();
      await auth.unlock('0000');
      expect(await auth.unlock('1234'), isTrue);
      expect(auth.failedUnlocks, 0);
      expect(auth.locked, isFalse);
    });
  });

  group('Demo links', () {
    test('reads settings from the query or the hash', () {
      final a = DemoConfig.fromUri(Uri.parse('http://x/?demo=1&tab=2#/'));
      expect(a.enabled, isTrue);
      expect(a.tab, 2);
      final b = DemoConfig.fromUri(Uri.parse('http://x/#/?demo=1&screen=quote'));
      expect(b.screen, 'quote');
      expect(DemoConfig.fromUri(Uri.parse('http://x/')).enabled, isFalse);
    });

    test('a demo session signs in without storing anything', () {
      final auth = AuthProvider(MemoryAuthService())..startDemoSession(DemoConfig.email);
      expect(auth.status, AuthStatus.signedIn);
      expect(auth.demo, isTrue);
    });
  });
}
