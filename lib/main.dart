

import 'package:final_project_/features/login_registation/data/datasource/auth_remote_data_source.dart';
import 'package:final_project_/features/login_registation/data/repository/auth_repository_impl.dart';
import 'package:final_project_/features/login_registation/domain/usecase/login_user.dart';
import 'package:final_project_/features/login_registation/domain/usecase/registration_user.dart';
import 'package:final_project_/features/login_registation/presentation/ui/login.dart';
import 'package:final_project_/features/login_registation/presentation/provider/auth_provider.dart';
import 'package:final_project_/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart' ;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
void main()async{
  WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final auth = FirebaseAuth.instance;
      
    final db = FirebaseDatabase.instance;

final dataSource = AuthRemoteDataSource(auth, db);
final repository = AuthRepositoryImpl(dataSource);
final registerUse = RegisterUser(repository);
final loginUseCase = LoginUser(repository);




  runApp(
     MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => appAuthProvider(
            loginUser: loginUseCase,
            registerUser: registerUse,
          ),
        ),
      ],
      child: const Myapp(),
    ),);
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      home:login_page() ,
    );
    
  }
}