import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../repositories/firestore_repository.dart';
import '../services/auth_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._authService, this._repo) {
    _sub = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  final FirestoreRepository _repo;
  StreamSubscription<User?>? _sub;
  StreamSubscription<AppUser?>? _userSub;

  AppUser? appUser;
  bool loading = false;
  String? error;

  User? get firebaseUser => _authService.currentUser;
  bool get isLoggedIn => firebaseUser != null;

  Future<void> signInGoogle() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _authService.signOut();

  Future<void> _onAuthChanged(User? user) async {
    await _userSub?.cancel();
    if (user == null) {
      appUser = null;
      notifyListeners();
      return;
    }
    _userSub = _repo.watchUser(user.uid).listen((value) {
      appUser = value;
      notifyListeners();
    });
  }

  Future<void> saveOnboarding({
    required String displayName,
    required DateTime birthDate,
    required String avatarUrl,
    required String themeMode,
  }) async {
    final user = firebaseUser;
    if (user == null) return;
    final role = _resolveRole(user.email ?? '');
    final appUser = AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName,
      firstName: displayName.split(' ').first,
      avatarUrl: avatarUrl,
      birthDate: birthDate,
      themeMode: themeMode,
      role: role,
    );
    await _repo.upsertUser(appUser);
  }

  UserRole _resolveRole(String email) {
    const operativo = {'dueno1@barbershop.com', 'dueno2@barbershop.com'};
    const tecnico = {'dev@barbershop.com'};
    if (tecnico.contains(email)) return UserRole.adminTecnico;
    if (operativo.contains(email)) return UserRole.adminOperativo;
    return UserRole.client;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
