import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grind/services/auth.dart';
import 'package:grind/services/models.dart';
import 'package:rxdart/rxdart.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final user = AuthService().user!;

  // Returns the user document as a stream for provider
  // should be used over getUser()
  Stream<UserData> streamUser() {
    return AuthService().userStream.switchMap((user) {
      if (user != null) {
        var ref = _db.collection('users').doc(user.uid);
        return ref.snapshots().map((doc) => UserData.fromJson(doc.data()!));
      } else {
        return Stream.fromIterable([UserData()]);
      }
    });
  }
}
