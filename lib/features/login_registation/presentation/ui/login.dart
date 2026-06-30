import 'dart:ui';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/login_registation/presentation/provider/auth_provider.dart';
import 'package:final_project_/features/login_registation/presentation/ui/registration.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

class login_page extends StatefulWidget {
  login_page({super.key});

  @override
  State<login_page> createState() => _login_pageState();
}

class _login_pageState extends State<login_page> {
  final TextEditingController emailcontroller = TextEditingController();
  final TextEditingController passwordcontroller = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    emailcontroller.dispose();
    passwordcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Full-screen luxury penthouse or modern architecture background image
          Positioned.fill(
            child: Image.asset('assets/image/imageee.png', fit: BoxFit.cover),
          ),
          
          // Slight blur and dark overlay gradient for readability
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.5),
                      Colors.black.withOpacity(0.85),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Brand Header
                            const Center(
                              child: Text(
                                "AVENUE ELITE",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  letterSpacing: 4.0,
                                  fontFamily: 'Serif',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 50),
                            
                            // Hero Text
                            Text(
                              "Find your dream home or plot.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.newsreader(
                                color: Colors.white,
                                fontSize: 40,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.bold,
                                height: 1.15,
                                shadows: [
                                  Shadow(
                                    color: Colors.white.withOpacity(0.2),
                                    blurRadius: 15,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 50),
                            
                            // Glassmorphism Login Card
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(40),
                                  color: Colors.white.withOpacity(0.1),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                    width: 1.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.25),
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                                    child: Container(
                                      padding: const EdgeInsets.all(32.0),
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(82, 255, 255, 255).withOpacity(0.85),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            "𝐋𝐨𝐠𝐢𝐧",
                                            style: TextStyle(
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              
                                              color: Color(0xFF0A192F), // Deep navy
                                            ),
                                          ),
                                          
                                          const SizedBox(height: 36),
                                          
                                          // Email Field
                                          Text(
                                            "EMAIL ADDRESS",
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.2,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          TextField(
                                            controller: emailcontroller,
                                            style: const TextStyle(fontSize: 15, color: Colors.black87),
                                            keyboardType: TextInputType.emailAddress,
                                            decoration: InputDecoration(
                                              hintText: "curator@avenue.elite",
                                              hintStyle: TextStyle(color: Colors.grey[400]),
                                              prefixIcon: Icon(Icons.mail_outline, color: Colors.grey[500]),
                                              filled: true,
                                              fillColor: const Color.fromARGB(210, 245, 245, 245),
                                              contentPadding: const EdgeInsets.symmetric(vertical: 18.0),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(16.0),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          
                                          // Password Field
                                          Text(
                                            "PASSWORD",
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.2,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          TextField(
                                            controller: passwordcontroller,
                                            obscureText: _obscurePassword,
                                            style: const TextStyle(fontSize: 15, color: Colors.black87),
                                            decoration: InputDecoration(
                                              hintText: "••••••••",
                                              hintStyle: TextStyle(color: Colors.grey[400]),
                                              prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[500]),
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                                  color: Colors.grey[500],
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    _obscurePassword = !_obscurePassword;
                                                  });
                                                },
                                              ),
                                              filled: true,
                                              fillColor: const Color.fromARGB(215, 245, 245, 245),
                                              contentPadding: const EdgeInsets.symmetric(vertical: 18.0),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(16.0),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          
                                          // Forgot Password
                                          Center(
                                            child: TextButton(
                                              onPressed: () {},
                                              child: Text(
                                                "Forgot your password?",
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          
                                          // Primary CTA Button
                                          Container(
                                            width: double.infinity,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(28),
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], // Deep navy gradient
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF0A192F).withOpacity(0.3),
                                                  blurRadius: 15,
                                                  offset: const Offset(0, 8),
                                                ),
                                              ],
                                            ),
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.transparent,
                                                shadowColor: Colors.transparent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(28),
                                                ),
                                              ),
                                              onPressed: () async {
                                                final loginProvider = Provider.of<appAuthProvider>(
                                                  context,
                                                  listen: false,
                                                );
                                                
                                                String email = emailcontroller.text.trim();
                                                String password = passwordcontroller.text.trim();
                                                
                                                // Validation
                                                if (!email.contains('@')) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Enter valid email')),
                                                  );
                                                  return;
                                                }
                                                
                                                if (password.length < 6) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Password must contain at least 6 characters')),
                                                  );
                                                  return;
                                                }
                                                
                                                try {
                                                  await loginProvider.login(email, password);
                                                  if (context.mounted) {
                                                    Navigator.pushReplacement(
                                                      context,
                                                      MaterialPageRoute(builder: (_) => HomeScreen()),
                                                    );
                                                  }
                                                } catch (e) {
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text("Login failed")),
                                                    );
                                                  }
                                                }
                                              },
                                              child: const Text(
                                                "LOGIN",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  letterSpacing: 2.0,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          
                                          const SizedBox(height: 32),
                                          
                                          // Create Account
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Don't have an account?",
                                                style: TextStyle(
                                                  color: Colors.grey[700],
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => Registration_page(),
                                                    ),
                                                  );
                                                },
                                                style: TextButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                ),
                                                child: const Text(
                                                  "Create Account",
                                                  style: TextStyle(
                                                    color: Color(0xFF0A192F),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
