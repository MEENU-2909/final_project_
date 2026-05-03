import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/login_registation/presentation/provider/auth_provider.dart';
import 'package:final_project_/features/login_registation/presentation/ui/registration.dart';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

class login_page extends StatelessWidget {
  login_page({super.key});

  final TextEditingController emailcontroller = TextEditingController();
  final TextEditingController passwordcontroller = TextEditingController();
  String? email;
  String? password;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       resizeToAvoidBottomInset: true, 
      body: Stack(
        children: [
          SizedBox(
            height: 250,
            width: double.infinity,
            child: Image.asset('assets/image/img.jpg', fit: BoxFit.cover),
          ),

          Container(
            height: 251,
            decoration: BoxDecoration(
              color: Colors.white,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.white.withOpacity(0.3),
                  Colors.white,
                ],
              ),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(185, 255, 255, 255),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.10,
                      left: MediaQuery.of(context).size.width * 0.1,
                      right: MediaQuery.of(context).size.width * 0.4,
                      bottom: MediaQuery.of(context).size.width * 0.06,
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Find your dream      home or plot.',
                        style: TextStyle(
                          fontSize: 30,
                          fontFamily: 'Italic',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(50),
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                            left: MediaQuery.of(context).size.width * 0.1,
                            right: MediaQuery.of(context).size.width * 0.1,
                            top: MediaQuery.of(context).size.width * 0.01,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text('Login', style: TextStyle(fontSize: 20)),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.04,
                            left: MediaQuery.of(context).size.width * 0.1,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              'EMAIL ADDRESS',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.01,
                            left: MediaQuery.of(context).size.width * 0.1,
                            right: MediaQuery.of(context).size.height * 0.1,
                          ),
                          child: TextField(
                            controller: emailcontroller,
                            decoration: InputDecoration(
                              hintText: '',
                              contentPadding: EdgeInsets.all(18.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25.0),
                              ),
                            ),
                          ),
                        ),
              
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.02,
                            left: MediaQuery.of(context).size.width * 0.1,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              'PASSWORD',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.01,
                            left: MediaQuery.of(context).size.width * 0.1,
                            right: MediaQuery.of(context).size.height * 0.1,
                          ),
                          child: TextField(
                            controller: passwordcontroller,
                            decoration: InputDecoration(
                              hintText: '',
                              contentPadding: EdgeInsets.all(18.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25.0),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.04,
                            left: MediaQuery.of(context).size.width * 0.1,
                            right: MediaQuery.of(context).size.height * 0.1,
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 50.0,
                                vertical: 20.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.0),
                              ),
                            ),
                            onPressed: () async {
                              final loginProvider = Provider.of<appAuthProvider>(
                                context,
                                listen: false,
                              );
              
                              String email = emailcontroller.text.trim();
                              String password = passwordcontroller.text.trim();
              
                              // validation
                              if (!email.contains('@')) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Enter valid email')),
                                );
                                return;
                              }
              
                              if (password.length < 6) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Weak password')),
                                );
                                return;
                              }
              
                              try {
                                await loginProvider.login(email, password);
              
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => HomeScreen()),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Login failed")),
                                );
                              }
                            },
              
                            // onPressed: () async {
                            //   email = emailcontroller.text.trim();
                            //   password = passwordcontroller.text.trim();
              
                            //   if (email == null ||
                            //       email!.isEmpty ||
                            //       !email!.contains('@')) {
                            //     ScaffoldMessenger.of(context).showSnackBar(
                            //       SnackBar(content: Text('Enter valid email')),
                            //     );
                            //     return;
                            //   }
              
                            //   if (password == null || password!.length < 6) {
                            //     ScaffoldMessenger.of(context).showSnackBar(
                            //       SnackBar(
                            //         content: Text(
                            //           'Password must be at least 6 characters',
                            //         ),
                            //       ),
                            //     );
                            //     return;
                            //   }
              
                            //   try {
                            //     await FirebaseAuth.instance
                            //         .signInWithEmailAndPassword(
                            //           email: email!,
                            //           password: password!,
                            //         );
              
                            //     Navigator.pushReplacement(
                            //       context,
                            //       MaterialPageRoute(
                            //         builder: (context) => HomeScreen(),
                            //       ),
                            //     );
                            //   } on FirebaseAuthException catch (e) {
                            //     String message = "Login failed";
              
                            //     if (e.code == 'user-not-found') {
                            //       message = "No user found";
                            //     } else if (e.code == 'wrong-password') {
                            //       message = "Wrong password";
                            //     } else if (e.code == 'invalid-email') {
                            //       message = "Invalid email";
                            //     }
              
                            //     ScaffoldMessenger.of(
                            //       context,
                            //     ).showSnackBar(SnackBar(content: Text(message)));
                            //   }
                            // },
                            child: Center(child: Text('LOGIN')),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.09,
                            left: MediaQuery.of(context).size.height * 0.1,
                          ),
              
                          child: Align(
                            alignment: Alignment.center,
                            child: Row(
                              children: [
                                Text('Don\' have a account? '),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Registration_page(),
                                      ),
                                    );
                                  },
                                  child: Text('Create Account'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
