


import 'package:final_project_/features/login_registation/data/datasource/auth_remote_data_source.dart';
import 'package:final_project_/features/login_registation/domain/entity/user_entity.dart';
import 'package:final_project_/features/login_registation/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Future<void> login(String email, String password) {
    return dataSource.login(email, password);
  }

  @override
  Future<void> register(UserEntity user) {
    return dataSource.register(
      user.name,
      user.email,
      user.phone,
      user.password,
    );
  }
}