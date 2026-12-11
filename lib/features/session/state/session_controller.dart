import 'package:flutter/widgets.dart';

/// The signed-in customer, as returned by the platform Identity Service
/// (`GET /v1/auth/me`) after a Google sign-in.
@immutable
class CustomerUser {
  const CustomerUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;

  String get firstName => name.split(' ').first;
}

/// Customer session. Customers sign in with Google (OIDC).
///
/// Today [signInWithGoogle] is faked. The real flow: native Google sign-in →
/// send the Google ID token to `POST /v1/auth/google` → the Identity Service
/// returns a platform session (short-lived JWT + rotating refresh token, kept
/// in Keychain / Keystore). Screens only talk to this controller, so they
/// won't change when that is wired up.
class SessionController extends ChangeNotifier {
  SessionController({
    this._user,
    this.delay = const Duration(milliseconds: 900),
  });

  /// A ready-made signed-in session (previews and tests).
  factory SessionController.signedIn() =>
      SessionController(user: demoUser, delay: Duration.zero);

  static const demoUser = CustomerUser(
    id: 'usr_c_1001',
    name: 'Aarav Kumar',
    email: 'aarav.kumar@gmail.com',
  );

  final Duration delay;
  CustomerUser? _user;
  bool _busy = false;

  CustomerUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get isBusy => _busy;

  Future<void> signInWithGoogle() async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(delay); // fake provider + backend round trip
      _user = demoUser;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Revokes the refresh session (`POST /v1/auth/logout`) and clears state.
  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}

/// Shares one [SessionController] with every widget below it.
class SessionScope extends InheritedNotifier<SessionController> {
  const SessionScope({
    super.key,
    required SessionController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Use inside build(): the widget rebuilds when the session changes.
  static SessionController watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  /// Use inside callbacks: no rebuild subscription.
  static SessionController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
