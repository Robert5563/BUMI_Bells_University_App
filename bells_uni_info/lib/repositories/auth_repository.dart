import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import '../models/authorized_user_model.dart';
import '../core/constants/app_strings.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

class AuthRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentUser => _authService.currentUser;

  // ─── Email derivation ─────────────────────────────────────────────────────

  /// Derives a hidden Firebase-compatible email from a login ID and role.
  ///
  /// Examples:
  ///   "2021/10414" + student  → "2021_10414@student.bells"
  ///   "STF013"    + staff     → "stf013@staff.bells"
  ///   "ADMIN001"  + admin     → "admin001@admin.bells"
  ///
  /// Users never see or enter this email.
  static String deriveEmail(String loginId, String role) {
    final sanitized = loginId
        .trim()
        .toLowerCase()
        .replaceAll('/', '_')
        .replaceAll('\\', '_')
        .replaceAll(' ', '_');

    final domain = switch (role.toLowerCase()) {
      'student' => 'student.bells',
      'staff' => 'staff.bells',
      'secretary' => 'staff.bells',
      _ => 'admin.bells',
    };

    return '$sanitized@$domain';
  }

  // ─── Registration ─────────────────────────────────────────────────────────

  /// Registration requires only loginId + password.
  /// Name, role, department, level, position are all fetched from Firestore.
  Future<UserModel> register({
    required String loginId,
    required String password,
  }) async {
    debugPrint('[AUTH] Registration started for ID: $loginId');

    // Step 1: Look up authorized_users
    debugPrint('[AUTH] Querying authorized_users...');
    final AuthorizedUserModel? auth =
        await _firestoreService.getAuthorizedUser(loginId);

    if (auth == null) {
      debugPrint('[AUTH] Registration failed: ID not found in authorized_users');
      throw const AuthException('Unauthorized user. ID not found in system.');
    }
    debugPrint('[AUTH] Found authorized user: name=${auth.name}, role=${auth.role}, used=${auth.used}');

    if (auth.used) {
      debugPrint('[AUTH] Registration failed: account already exists (used=true)');
      throw const AuthException(AppStrings.alreadyRegistered);
    }

    final syntheticEmail = deriveEmail(loginId, auth.role);
    debugPrint('[AUTH] Generated hidden email: $syntheticEmail');

    try {
      // Step 2: Create Firebase Auth account
      debugPrint('[AUTH] Creating Firebase Auth account...');
      final credential = await _authService.createUserWithEmailAndPassword(
        email: syntheticEmail,
        password: password,
      );
      await _authService.updateDisplayName(auth.name);
      final uid = credential.user!.uid;
      debugPrint('[AUTH] Firebase Auth account created. UID: $uid');

      // Step 3: Build and save UserModel
      final userModel = UserModel(
        uid: uid,
        loginId: loginId.trim(),
        name: auth.name,
        role: UserRoleExtension.fromString(auth.role),
        department: auth.department,
        level: auth.level,
        position: StaffPositionExtension.fromString(auth.position),
        createdAt: DateTime.now(),
      );

      debugPrint('[AUTH] Saving user to Firestore users collection...');
      await _firestoreService.createUser(userModel);
      debugPrint('[AUTH] User saved. role=${userModel.role.name}, dept=${userModel.department}');

      // Step 4: Mark authorized_users document as used
      debugPrint('[AUTH] Marking authorized_users doc as used: ${auth.docId}');
      await _firestoreService.markVerificationIdUsed(auth.docId);
      debugPrint('[AUTH] Registration complete. Routing to: ${userModel.role.name} dashboard');

      return userModel;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AUTH] Firebase Auth error during registration: ${e.code} — ${e.message}');
      throw AuthException(_mapFirebaseError(e.code));
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  /// Login requires only loginId + password.
  /// Role is looked up from the users collection to derive the correct email.
  Future<UserModel> login({
    required String loginId,
    required String password,
  }) async {
    debugPrint('[AUTH] Login started for ID: $loginId');

    // Step 1: Find registered user by loginId → get role → derive email
    debugPrint('[AUTH] Looking up user in users collection...');
    final existing = await _firestoreService.getUserByLoginId(loginId);
    if (existing == null) {
      debugPrint('[AUTH] Login failed: no account found for ID: $loginId');
      throw const AuthException(
          'No account found for this ID. Please register first.');
    }
    debugPrint('[AUTH] User found. role=${existing.role.name}, name=${existing.name}');

    final syntheticEmail = deriveEmail(loginId, existing.role.name);
    debugPrint('[AUTH] Generated hidden email: $syntheticEmail');

    try {
      // Step 2: Sign in to Firebase Auth
      debugPrint('[AUTH] Signing in to Firebase Auth...');
      final credential = await _authService.signInWithEmailAndPassword(
        email: syntheticEmail,
        password: password,
      );
      final uid = credential.user!.uid;
      debugPrint('[AUTH] Firebase Auth sign-in successful. UID: $uid');

      // Step 3: Re-fetch fresh profile by UID
      final userModel = await _firestoreService.getUser(uid) ?? existing;
      debugPrint('[AUTH] Login complete. Routing to: ${userModel.role.name} dashboard');
      return userModel;
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AUTH] Firebase Auth error during login: ${e.code} — ${e.message}');
      throw AuthException(_mapFirebaseError(e.code));
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Future<void> signOut() async => _authService.signOut();

  Stream<UserModel?> streamCurrentUserProfile() {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _firestoreService.streamUser(uid);
  }

  Future<AuthorizedUserModel?> lookupVerificationId(String id) async =>
      _firestoreService.getAuthorizedUser(id);

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AppStrings.alreadyRegistered;
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found':
        return AppStrings.wrongCredentials;
      case 'weak-password':
        return AppStrings.weakPassword;
      case 'network-request-failed':
        return AppStrings.networkError;
      default:
        return AppStrings.genericError;
    }
  }
}
