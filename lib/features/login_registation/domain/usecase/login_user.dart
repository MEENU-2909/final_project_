import 'package:final_project_/features/login_registation/domain/entity/user_entity.dart';
import 'package:final_project_/features/login_registation/domain/repository/auth_repository.dart';


class LoginUser {
  final AuthRepository repository;

  LoginUser(this.repository);

  Future<void> call(UserEntity user) {
    return repository.login(user.email,user.password);
  }
}