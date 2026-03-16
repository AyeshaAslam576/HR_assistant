import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/storage_service.dart';

/// Required for Google Sign-In on Android. Paste your WEB client ID here (not Android client ID).
/// Get it: Firebase Console → Project settings → Your apps → add/select "Web" app → copy "Web client ID"
///   OR: Google Cloud Console → APIs & Services → Credentials → OAuth 2.0 Client IDs → type "Web" → copy Client ID.
/// Format: 431476965054-xxxxxxxxxxxx.apps.googleusercontent.com
const String _kGoogleServerClientId = '431476965054-lcrud1aj8ue9uak3g9813cocbb94gn3s.apps.googleusercontent.com'; // TODO: paste Web client ID for Google Sign-In

class FirebaseAuthService extends GetxService {
  static const String _usersCollection = 'users';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService storage = Get.find();

  /// Write or update user role in Firestore (source of truth for role).
  Future<void> _setUserRoleInFirestore(String uid, String role, {String? email, String? displayName}) async {
    await _firestore.collection(_usersCollection).doc(uid).set({
      'role': role,
      if (email != null) 'email': email,
      if (displayName != null) 'displayName': displayName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Read role from Firestore; returns null if doc does not exist.
  Future<String?> _getUserRoleFromFirestore(String uid) async {
    final doc = await _firestore.collection(_usersCollection).doc(uid).get();
    return doc.data()?['role'] as String?;
  }

  /// LOGIN – sync role from Firestore to local storage for upload/update authorization.
  Future<UserCredential?> loginuser(String email, String password) async {
    debugPrint('FirebaseAuthService: loginuser() called for $email');
    try {
      debugPrint('FirebaseAuthService: calling signInWithEmailAndPassword...');
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint('FirebaseAuthService: signInWithEmailAndPassword succeeded');
      debugPrint('FirebaseAuthService: user uid=${credential.user?.uid}');

      final uid = credential.user!.uid;
      debugPrint('FirebaseAuthService: syncing role from Firestore...');
      await storage.setUserId(uid);
      await storage.setFirstTimeUser(false);

      final role = await _getUserRoleFromFirestore(uid);
      debugPrint('FirebaseAuthService: role from Firestore=$role');
      await storage.setuserRole(role ?? 'employee');
      if (role == null) {
        await _setUserRoleInFirestore(uid, 'employee', email: email);
      }
      debugPrint('FirebaseAuthService: login complete');

      return credential;
    } catch (e, st) {
      debugPrint('FirebaseAuthService: Login Error: $e');
      debugPrint('FirebaseAuthService: Error type: ${e.runtimeType}');
      if (e is FirebaseAuthException) {
        debugPrint('FirebaseAuthService: code=${e.code} message=${e.message}');
      }
      debugPrint('FirebaseAuthService: StackTrace: $st');
      rethrow;
    }
  }

  /// REGISTER – save role to Firestore and local storage.
  Future<UserCredential?> register(
    String email,
    String password,
    String role,
    String name,
    String phone,
  ) async {
    debugPrint('FirebaseAuthService: register() called for $email');
    try {
      debugPrint('FirebaseAuthService: calling createUserWithEmailAndPassword...');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint('FirebaseAuthService: createUserWithEmailAndPassword succeeded');

      final uid = credential.user!.uid;
      await _setUserRoleInFirestore(uid, role, email: email, displayName: name);
      await storage.setUserId(uid);
      await storage.setuserRole(role);
      await storage.setFirstTimeUser(false);

      return credential;
    } catch (e, st) {
      debugPrint('FirebaseAuthService: Register Error: $e');
      debugPrint('FirebaseAuthService: StackTrace: $st');
      rethrow;
    }
  }

  /// Google sign-in – use role from Firestore if present, else set default and write to Firestore.
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        serverClientId: Platform.isAndroid && _kGoogleServerClientId.isNotEmpty
            ? _kGoogleServerClientId
            : null,
      );

      final GoogleSignInAccount? account = await googleSignIn.authenticate();
      if (account == null) return null;

      const List<String> scopes = <String>['email', 'profile'];
      final GoogleSignInClientAuthorization authorization =
          await account.authorizationClient.authorizeScopes(scopes);

      final String? accessToken = authorization.accessToken;
      final String? idToken = (await account.authentication).idToken;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        final uid = user.uid;
        String role = await _getUserRoleFromFirestore(uid) ?? 'hr_manager';
        await _setUserRoleInFirestore(uid, role, email: user.email, displayName: user.displayName);
        await storage.setUserId(uid);
        await storage.setuserRole(role);
        await storage.setFirstTimeUser(false);
      }

      return user;
    } catch (e) {
      print("Error during Google Sign-In: $e");
      return null;
    }
  }
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      print("Password reset error: $e");
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {}
  }

}