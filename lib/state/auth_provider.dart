import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  AuthStatus status = AuthStatus.unknown;
  String? email;
  String? error;
  bool busy = false;

  /// App lock: when on, the app asks for the PIN after it was hidden.
  bool appLockEnabled = true;
  bool locked = false;
  String? lockError;

  /// Wrong PINs in a row on the lock screen. At [maxUnlockAttempts] the
  /// session is ended and the user must sign in again.
  int failedUnlocks = 0;
  static const maxUnlockAttempts = 5;

  /// True when the session was started by the demo link (sample data, no storage).
  bool demo = false;

  /// Starts a sample session for screenshots and demos without touching storage.
  void startDemoSession(String demoEmail) {
    demo = true;
    email = demoEmail;
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  void lock() {
    if (status != AuthStatus.signedIn || !appLockEnabled || locked) return;
    locked = true;
    lockError = null;
    notifyListeners();
  }

  Future<bool> unlock(String pin) async {
    final ok = demo ? pin.length == 4 : await _service.verifyPin(pin);
    if (ok) {
      locked = false;
      lockError = null;
      failedUnlocks = 0;
    } else {
      failedUnlocks++;
      final left = maxUnlockAttempts - failedUnlocks;
      if (left <= 0) {
        await signOut();
        error = 'Too many wrong PINs. Sign in again to keep your wallet safe.';
        notifyListeners();
        return false;
      }
      lockError = 'Wrong PIN. $left ${left == 1 ? 'try' : 'tries'} left.';
    }
    notifyListeners();
    return ok;
  }

  void setAppLock(bool value) {
    appLockEnabled = value;
    notifyListeners();
  }

  Future<void> restore() async {
    if (demo) return;
    email = await _service.restoreSession();
    status = email == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> signIn(String email, String pin) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _service.signIn(email: email, pin: pin);
      this.email = email.trim();
      status = AuthStatus.signedIn;
    } on ArgumentError catch (e) {
      error = e.message.toString();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    email = null;
    locked = false;
    failedUnlocks = 0;
    demo = false;
    status = AuthStatus.signedOut;
    notifyListeners();
  }
}
