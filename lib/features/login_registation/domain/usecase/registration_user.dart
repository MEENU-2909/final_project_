import 'package:final_project_/features/login_registation/domain/entity/user_entity.dart';
import 'package:final_project_/features/login_registation/domain/repository/auth_repository.dart';


class RegisterUser {
  final AuthRepository authRepository;

  RegisterUser(this.authRepository);

  Future<void> call(UserEntity user) {
    return authRepository.register(user);
  }
}