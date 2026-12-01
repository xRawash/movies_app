import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/sources/api_constants.dart';
import 'package:movies_app/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel?> getCurrentUser();
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  });
  Future<UserModel> loginWithGoogle();
  Future<UserModel> signUpWithGoogle({required String phoneNumber});
  Future<void> resetPassword({required String email});
  Future<void> signOut();
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSourceImpl(
    this._firebaseAuth,
    this._firestore,
    this._googleSignIn,
  );

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(ApiConstants.usersCollection);

  Future<UserModel?> _fetchUserDoc(String uid) async {
    final snapshot = await _usersCollection.doc(uid).get();
    final data = snapshot.data();
    return data == null ? null : UserModel.fromJson(data);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final user = await _fetchUserDoc(firebaseUser.uid);
    if (user == null) {
      await _firebaseAuth.signOut();
      return null;
    }
    return user;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = await _fetchUserDoc(credential.user!.uid);
    if (user == null) {
      await _firebaseAuth.signOut();
      throw FirebaseAuthException(
        code: 'profile-not-found',
        message: 'No profile found',
      );
    }
    return user;
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = UserModel(
      id: credential.user!.uid,
      name: name,
      email: email,
      phone: phoneNumber,
      avatarName: avatarName,
    );
    try {
      await _usersCollection.doc(user.id).set(user.toJson());
    } catch (_) {
      await _firebaseAuth.currentUser?.delete();
      rethrow;
    }
    return user;
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    final googleUser = await _googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    final userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    final user = await _fetchUserDoc(userCredential.user!.uid);
    if (user == null) {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      throw FirebaseAuthException(
        code: 'profile-not-found',
        message: 'No profile found',
      );
    }
    return user;
  }

  @override
  Future<UserModel> signUpWithGoogle({required String phoneNumber}) async {
    final googleUser = await _googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    final userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    final firebaseUser = userCredential.user!;
    final existing = await _fetchUserDoc(firebaseUser.uid);

    if (existing != null) {
      return existing;
    }

    final user = UserModel(
      id: firebaseUser.uid,
      name: googleUser.displayName ?? '',
      email: googleUser.email,
      phone: phoneNumber,
    );
    try {
      await _usersCollection.doc(user.id).set(user.toJson());
    } catch (_) {
      await _firebaseAuth.currentUser?.delete();
      await _googleSignIn.signOut();
      rethrow;
    }
    return user;
  }

  @override
  Future<void> resetPassword({required String email}) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore Google sign-out errors if user was not signed in with Google.
    }
  }
}
