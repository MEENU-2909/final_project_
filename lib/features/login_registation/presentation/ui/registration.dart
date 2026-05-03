import 'package:final_project_/features/login_registation/presentation/ui/login.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:final_project_/features/login_registation/presentation/provider/auth_provider.dart';
import 'package:provider/provider.dart';


class Registration_page extends StatelessWidget {
  Registration_page({super.key});

  DatabaseReference ref = FirebaseDatabase.instance.ref();

  final TextEditingController namecontroller = TextEditingController();

  final TextEditingController emailcontroller = TextEditingController();

  final TextEditingController phonecontroller = TextEditingController();

  final TextEditingController passwordcontroller = TextEditingController();

  String? name;

  String? email;

  String? phone;

  String? password;

  // @override
  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.3,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://photos.zillowstatic.com/fp/f383319f3baf51ed242890788b51ecbe-cc_ft_1536.jpg',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: MediaQuery.of(context).size.height * 0.70,
                color: const Color.fromARGB(137, 238, 236, 236),
              ),
            ],
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.7,
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color.fromARGB(
                      26,
                      255,
                      255,
                      255,
                    ).withOpacity(0.8),
                    width: 10,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Join Our Exclusive Property Network',
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
                      child: TextField(
                        controller: namecontroller,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          labelStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: const Color.fromARGB(174, 255, 255, 255),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
                      child: TextField(
                        controller: emailcontroller,
                        decoration: InputDecoration(
                          labelText: 'Email Address',
                          labelStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: const Color.fromARGB(174, 255, 255, 255),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
                      child: TextField(
                        controller: phonecontroller,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          labelStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),

                          filled: true,
                          fillColor: const Color.fromARGB(174, 255, 255, 255),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: const Color.fromARGB(174, 255, 255, 255),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
                      child: TextField(
                        controller: passwordcontroller,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          labelStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),

                          filled: true,
                          fillColor: const Color.fromARGB(174, 255, 255, 255),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: const Color.fromARGB(174, 255, 255, 255),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                          padding: EdgeInsets.only(
                            left: MediaQuery.of(context).size.width * 0.1,
                            right: MediaQuery.of(context).size.width * 0.1,
                            top: 17,
                            bottom: 17,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
  final registerProvider =
      Provider.of <appAuthProvider>(context, listen: false);
    print(registerProvider.runtimeType);

  String name = namecontroller.text.trim();
  String email = emailcontroller.text.trim();
  String phone = phonecontroller.text.trim();
  String password = passwordcontroller.text.trim();

  // ✅ validation (UI layer OK)
  if (!email.contains('@')) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Enter valid email')));
    return;
  }

  if (password.length < 6) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Weak password')));
    return;
  }

  try {
    await registerProvider.register(name, email, phone, password);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Success")));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => login_page()),
    );
  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Registration failed")));
  }
},
                        // onPressed: () async {
                        //   email = emailcontroller.text.trim();
                        //   password = passwordcontroller.text.trim();
                        //   name = namecontroller.text.trim();
                        //   phone = phonecontroller.text.trim();

                        //   // validation
                        //   if (email!.isEmpty || !email!.contains('@')) {
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(content: Text('Enter valid email')),
                        //     );
                        //     return;
                        //   }

                        //   if (password!.length < 6) {
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: Text(
                        //           'Password must be at least 6 characters',
                        //         ),
                        //       ),
                        //     );
                        //     return;
                        //   }

                        //   if (phone!.length != 10) {
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: Text('Enter valid phone number'),
                        //       ),
                        //     );
                        //     return;
                        //   }

                        //   try {
                        //     // 🔥 STEP 1: Create user in FirebaseAuth
                        //     UserCredential userCredential = await FirebaseAuth
                        //         .instance
                        //         .createUserWithEmailAndPassword(
                        //           email: email!,
                        //           password: password!,
                        //         );

                        //     String uid = userCredential.user!.uid;

                        //     // 🔥 STEP 2: Save extra data in Realtime Database
                        //     await FirebaseDatabase.instance
                        //         .ref()
                        //         .child('user')
                        //         .child(uid)
                        //         .set({
                        //           'name': name,
                        //           'email': email,
                        //           'phone': phone,
                        //         });

                        //     // ✅ success
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: Text("Registration successful"),
                        //       ),
                        //     );

                        //     Navigator.pushReplacement(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) => login_page(),
                        //       ),
                        //     );
                        //   } on FirebaseAuthException catch (e) {
                        //     String message = "Registration failed";

                        //     if (e.code == 'email-already-in-use') {
                        //       message = "Email already registered";
                        //     } else if (e.code == 'invalid-email') {
                        //       message = "Invalid email";
                        //     } else if (e.code == 'weak-password') {
                        //       message = "Weak password";
                        //     }

                        //     ScaffoldMessenger.of(
                        //       context,
                        //     ).showSnackBar(SnackBar(content: Text(message)));
                        //   }
                        // },
                        child: Center(
                          child: Text(
                            'Create Aaccount',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.05,
                        left: MediaQuery.of(context).size.height * 0.03,
                      ),
                      child: Row(
                        children: [
                          Text('Already have an account ? '),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => login_page(),
                                ),
                              );
                            },
                            child: Text('Login in '),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
