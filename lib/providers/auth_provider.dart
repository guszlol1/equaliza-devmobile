import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_provider.dart';

class AppUser {
  const AppUser({required this.uid, required this.name, this.email});

  final String uid;
  final String name;
  final String? email;
}

abstract class AuthService {
  AppUser? get currentUser;
  Stream<AppUser?> get userChanges;
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final fb.FirebaseAuth _auth;

  static AppUser? _map(fb.User? u) {
    if (u == null) return null;
    final name = (u.displayName?.trim().isNotEmpty ?? false)
        ? u.displayName!.trim()
        : (u.email?.split('@').first ?? u.uid.substring(0, 6));
    return AppUser(uid: u.uid, name: name, email: u.email);
  }

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AppUser?> get userChanges => _auth.userChanges().map(_map);

  @override
  Future<void> signOut() => _auth.signOut();
}

// login falso para o modo demonstração e os testes
class DemoAuthService implements AuthService {
  DemoAuthService({bool signedIn = true})
      : _user = signedIn ? _demoUser : null;

  static const _demoUser =
      AppUser(uid: 'demo', name: 'Demo', email: 'demo@example.com');

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get userChanges => _controller.stream;

  void signIn() {
    _user = _demoUser;
    _controller.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

final firebaseEnabledProvider = Provider<bool>((ref) => true);

final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(fb.FirebaseAuth.instance),
);

class CurrentUserNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    final service = ref.watch(authServiceProvider);
    final sub = service.userChanges.listen((user) => state = user);
    ref.onDispose(sub.cancel);
    return service.currentUser;
  }
}

final currentUserProvider =
    NotifierProvider<CurrentUserNotifier, AppUser?>(CurrentUserNotifier.new);

// modo visitante: entra sem login e o progresso fica só neste aparelho
class GuestNotifier extends Notifier<bool> {
  static const _key = 'auth.guest';

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(_key) ?? false;

  void set(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setBool(_key, value);
  }
}

final guestProvider =
    NotifierProvider<GuestNotifier, bool>(GuestNotifier.new);

// identifica quem está jogando: o uid, "guest" ou null (precisa da tela de login)
final sessionProvider = Provider<String?>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  if (uid != null) return uid;
  return ref.watch(guestProvider) ? 'guest' : null;
});
