import 'package:final_project_/features/login_registation/domain/entity/user_entity.dart';


abstract class AuthRepository {
  Future<void> login(String email, String password);
  Future<void> register(UserEntity user);
}