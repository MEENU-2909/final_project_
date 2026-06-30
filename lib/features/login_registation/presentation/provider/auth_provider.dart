import 'package:final_project_/features/login_registation/domain/usecase/registration_user.dart';
import 'package:flutter/material.dart';
import '../../domain/entity/user_entity.dart';
import '../../domain/usecase/login_user.dart';

class appAuthProvider with ChangeNotifier {
  final LoginUser loginUser;
  final RegisterUser registerUser;

  appAuthProvider({required this.loginUser, required this.registerUser});

  Future<void> login(String email, String password) async {
    final User = UserEntity(
      name: '',
      email: email,
      phone: '',
      password: password,
    );
    await loginUser(User);
  }

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    final user = UserEntity(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );

    await registerUser(user);
  }
}
