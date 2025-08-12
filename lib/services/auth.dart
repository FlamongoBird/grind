import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final userStream = FirebaseAuth.instance.authStateChanges();
  final user = FirebaseAuth.instance.currentUser;

  /// Anonymous Firebase login
  Future<void> anonLogin() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } on FirebaseAuthException {
      // handle error
      print("Firebase Auth Exception");
    }
  }

  /// Email/Password Firebase Login
  Future<bool> emailLogin(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        print('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        print('Wrong password provided for that user.');
      }
      return false;
    }
  }

  Future<bool> emailSignup(String email, String password) async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      // TODO: Need to add code to catch all other firebase exceptions
      // ie: invalid-email, operation-notallowed, wrong-password, invalid-email, user-disabled, user-not-found, network-request-failed etc.
      // probably just add a catch all at the end for ones the user isn't going to understand

      switch (e.code) {
        case 'weak-password':
          print("Password is too weak");
        case 'email-already-in-use':
          print('Email taken');
        case 'invalid-email':
          print("Invalid Email");
        case 'network-request-failed':
          print("Network Request Failed. Try Again");
      }
      return false;
    } catch (e) {
      print("Error: ");
      print(e);
      return false;
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }
}
