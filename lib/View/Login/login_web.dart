import 'package:bright_weddings/Component/Forms/login_form.dart';
import 'package:bright_weddings/Component/footer.dart';
import 'package:bright_weddings/Helper/size_config.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Component/AppBar/header.dart';
import '../../Helper/colors.dart';

class LoginWeb extends StatefulWidget {
  const LoginWeb({super.key});

  @override
  _LoginWebState createState() => _LoginWebState();
}

class _LoginWebState extends State<LoginWeb> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  // Email Login with better error handling
  void loginUser() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter both email and password")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Successful!")),
      );

      Navigator.pushReplacementNamed(context, "/home");
    } catch (e) {
      String errorMessage = "Login Failed";
      if (e.toString().contains('user-not-found')) {
        errorMessage = "No user found with this email";
      } else if (e.toString().contains('wrong-password')) {
        errorMessage = "Incorrect password";
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = "Invalid email format";
      } else if (e.toString().contains('network-request-failed')) {
        errorMessage = "Network error. Please check your connection";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
      print("Login error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use full-screen background image
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/brightWedding.png'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
            colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.18), BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Left side - Branding (transparent over background)
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(40),
                  color: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bright Weddings",
                        style: GoogleFonts.pacifico(
                          fontSize: 60,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Find your perfect match with our trusted matrimony services.",
                        style: GoogleFonts.roboto(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 40),
                      // Main branding image
                      Image.asset(
                        'assets/images/brightwedding.png',
                        height: 400,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),

              // Right side - Card with form; buttons pinned to bottom
              Expanded(
                child: Container(
                  margin: EdgeInsets.all(40),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      // Scrollable form region
                      Expanded(
                        child: SingleChildScrollView(
                          physics: BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: 8),
                              Text(
                                "Welcome Back!",
                                style: GoogleFonts.lobster(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF57C00),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 24),

                              // Email Field
                              TextField(
                                controller: emailController,
                                decoration: InputDecoration(
                                  labelText: "Email",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  prefixIcon: Icon(Icons.email,
                                      color: Color(0xFFF57C00)),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                ),
                              ),
                              SizedBox(height: 16),

                              // Password Field
                              TextField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: "Password",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  prefixIcon: Icon(Icons.lock,
                                      color: Color(0xFFF57C00)),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                ),
                              ),
                              SizedBox(height: 16),

                              // optional additional content, links, or social logins
                            ],
                          ),
                        ),
                      ),

                      // Buttons area fixed at bottom of the card
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : loginUser,
                              child: _isLoading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2))
                                  : Text(
                                      "Login",
                                      style: GoogleFonts.roboto(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isLoading
                                    ? Colors.grey
                                    : Color(0xFFFFA726),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/register');
                            },
                            child: Text(
                              "Don't have an account? Register here",
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                color: Color(0xFFF57C00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
