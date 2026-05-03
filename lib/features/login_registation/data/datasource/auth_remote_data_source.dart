import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseDatabase database;

  AuthRemoteDataSource(this.auth, this.database);

  Future<void> login(String email, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register(
      String name, String email, String phone, String password) async {

    UserCredential userCredential =
        await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    String uid = userCredential.user!.uid;

    await database.ref().child('users').child(uid).set({
      'name': name,
      'email': email,
      'phone': phone,
    });
  }
}