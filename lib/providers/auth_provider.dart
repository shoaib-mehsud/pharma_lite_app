import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/mock_pharmacy_data.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Authentication & RBAC state supporting live Firebase Auth + local demo mode.
class AuthProvider extends ChangeNotifier {
  AuthProvider({this.useFirebase = false, AuthService? authService})
    : _authService = useFirebase ? (authService ?? AuthService()) : null {
    if (!useFirebase) {
      _users.addAll(MockPharmacyData.initialUsers());
    }
  }

  final bool useFirebase;
  final AuthService? _authService;

  final List<UserModel> _users = [];
  final Map<String, String> _passwords = {};
  StreamSubscription<List<UserModel>>? _staffSub;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isFirebaseEnabled => useFirebase;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isOwner => _currentUser?.isOwner ?? false;
  bool get isStaff => _currentUser?.isStaff ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<UserModel> get staffMembers =>
      _users.where((u) => u.isStaff).toList(growable: false);

  /// Restores an existing Firebase Auth session on app startup.
  Future<bool> restoreSession() async {
    final service = _authService;
    if (!useFirebase || service == null) return false;
    final user = await service.loadCurrentUser();
    _currentUser = user;
    if (user != null && user.isOwner) {
      _listenToStaff();
    } else {
      await _cancelStaffSub();
    }
    notifyListeners();
    return user != null;
  }

  /// Quick demo sign-in as Owner (local mode only).
  void loginAsOwner() {
    if (useFirebase) return;
    _currentUser = _users.firstWhere((u) => u.isOwner);
    notifyListeners();
  }

  /// Quick demo sign-in as Staff (local mode only).
  void loginAsStaff() {
    if (useFirebase) return;
    _currentUser = _users.firstWhere((u) => u.isStaff && u.isActive);
    notifyListeners();
  }

  /// Async sign-in using Firebase Auth when enabled, or local accounts otherwise.
  Future<String?> signInWithEmailAsync(String email, String password) async {
    if (!useFirebase || _authService == null) {
      return loginWithEmail(email, password);
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _currentUser = user;
      if (user.isOwner) {
        _listenToStaff();
      } else {
        await _cancelStaffSub();
        _users.clear();
      }
      return null;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return e.message;
    } catch (e) {
      final msg = 'Sign-in failed: $e';
      _errorMessage = msg;
      return msg;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Synchronous local sign-in used by unit tests and offline demo mode.
  String? loginWithEmail(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.trim().isEmpty) {
      return 'Please enter both email and password.';
    }
    final match = _users.where((u) => u.email.toLowerCase() == normalized);
    if (match.isEmpty) {
      return 'No account found for $normalized.';
    }
    final user = match.first;
    final storedPassword = _passwords[normalized];
    if (storedPassword != null && storedPassword != password.trim()) {
      return 'Incorrect password for $normalized.';
    }
    if (!user.isActive) {
      return 'This account has been deactivated by the Owner.';
    }
    _currentUser = user;
    notifyListeners();
    return null;
  }

  /// Async Owner registration using Firebase Auth when enabled.
  Future<String?> signUpOwnerAsync({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!useFirebase || _authService == null) {
      signUpOwner(name: name, email: email);
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.signUpOwner(
        name: name,
        email: email,
        password: password,
      );
      _currentUser = user;
      _listenToStaff();
      return null;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return e.message;
    } catch (e) {
      final msg = 'Registration failed: $e';
      _errorMessage = msg;
      return msg;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a new Owner account locally.
  void signUpOwner({required String name, required String email}) {
    final newOwner = UserModel(
      uid: 'user-owner-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: 'OWNER',
      isActive: true,
    );
    _users.add(newOwner);
    _currentUser = newOwner;
    notifyListeners();
  }

  /// Owner-only: creates a Staff account via secondary [FirebaseApp] in Firebase mode.
  Future<String?> createStaffAsync({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!isOwner) return 'Only the Owner can create staff accounts.';
    if (!useFirebase || _authService == null) {
      return createStaff(name: name, email: email, password: password);
    }

    _isLoading = true;
    notifyListeners();
    try {
      await _authService.createStaff(
        name: name,
        email: email,
        password: password,
      );
      return null;
    } on AuthServiceException catch (e) {
      return e.message;
    } catch (e) {
      return 'Failed to create staff account: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Local staff creation used by offline demo mode / tests.
  String? createStaff({
    required String name,
    required String email,
    String? password,
  }) {
    if (!isOwner) return 'Only the Owner can create staff accounts.';
    final normalized = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalized)) {
      return 'An account with $normalized already exists.';
    }
    _users.add(
      UserModel(
        uid: 'user-staff-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: normalized,
        role: 'STAFF',
        isActive: true,
      ),
    );
    if (password != null && password.trim().isNotEmpty) {
      _passwords[normalized] = password.trim();
    }
    notifyListeners();
    return null;
  }

  Future<String?> toggleStaffActiveAsync(String uid) async {
    if (!isOwner) return 'Only the Owner can update staff status.';
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx == -1) return 'Staff account not found.';

    if (!useFirebase || _authService == null) {
      toggleStaffActive(uid);
      return null;
    }

    try {
      final nextState = !_users[idx].isActive;
      await _authService.setStaffActive(uid: uid, isActive: nextState);
      return null;
    } catch (e) {
      return 'Failed to update staff status: $e';
    }
  }

  void toggleStaffActive(String uid) {
    if (!isOwner) return;
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(isActive: !_users[idx].isActive);
    notifyListeners();
  }

  /// Owner-only: updates the signed-in Owner's display name.
  Future<String?> updateCurrentUserNameAsync(String name) async {
    final user = _currentUser;
    if (user == null) return 'Not signed in.';
    if (!user.isOwner) return 'Only the Owner can edit profile details.';
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    if (!useFirebase || _authService == null) {
      _currentUser = user.copyWith(name: trimmed);
      final idx = _users.indexWhere((u) => u.uid == user.uid);
      if (idx != -1) _users[idx] = _currentUser!;
      notifyListeners();
      return null;
    }

    _isLoading = true;
    notifyListeners();
    try {
      await _authService.updateProfileName(uid: user.uid, name: trimmed);
      _currentUser = user.copyWith(name: trimmed);
      return null;
    } catch (e) {
      return 'Failed to update profile: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logoutAsync() async {
    await _cancelStaffSub();
    if (useFirebase && _authService != null) {
      await _authService.signOut();
      _users.clear();
    }
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void logout() {
    _cancelStaffSub();
    _currentUser = null;
    notifyListeners();
  }

  void _listenToStaff() {
    final service = _authService;
    if (service == null) return;
    _staffSub?.cancel();
    _staffSub = service.watchStaffMembers().listen(
      (members) {
        _users
          ..clear()
          ..addAll(members);
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Staff stream error: $e');
      },
    );
  }

  Future<void> _cancelStaffSub() async {
    await _staffSub?.cancel();
    _staffSub = null;
  }

  @override
  void dispose() {
    _staffSub?.cancel();
    super.dispose();
  }
}
