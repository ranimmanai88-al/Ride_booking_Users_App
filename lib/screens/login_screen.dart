import 'package:flutter/material.dart';
import 'package:users_app_final/screens/signup_screen.dart';

import '../user_info.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_validator.dart';
import '../widgets/loading_dialog.dart';
import '../database_helper.dart';
import '../widgets/snackbar.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  loginFormValidation() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      displaySnackBar("All fields are required", context);
    } else if (!FormValidator.isValidEmail(email)) {
      displaySnackBar("Email format is invalid.", context);
    } else if (!FormValidator.isValidPassword(password)) {
      displaySnackBar("Password must be at least 6 characters.", context);
    } else {
      loginUser();
    }
  }

  loginUser() async {
    showDialog(
      context: context,
      builder: (BuildContext context) => LoadingDialog(),
    );

    try {
      final user = await _databaseHelper.getUserByEmail(emailController.text.trim());

      if (user != null && user['password'] == passwordController.text.trim()) {
        // Set user info
        nameOfUser = user['name'];
        phoneOfUser = user['phone'];
        emailOfUser = user['email'];

        displaySnackBar("You are Logged-in successfully. You can make now riding requests", context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (c) => const HomeScreen()),
        );
      } else {
        displaySnackBar("Invalid email or password", context);
        Navigator.pop(context);
      }
    } catch (error) {
      displaySnackBar("Login failed: $error", context);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          Image.asset(
            "assets/images/users_app.jpg",
            width: MediaQuery.of(context).size.width * 0.7,
          ),

          const SizedBox(height: 20),

          Text(
            "Login as a User",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontFamily: "MontserratBold",
              color: Colors.white70,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24),
            child: Column(
              children: [
                CustomTextField(
                  controller: emailController,
                  label: "User Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 30),

                CustomTextField(
                  controller: passwordController,
                  label: "User Password",
                  isPassword: true,
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: loginFormValidation,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    backgroundColor: const Color(0xFFE8EAF6),
                  ),
                  child: Text(
                    "Login",
                    style: TextStyle(
                        fontSize: 20,
                        fontFamily: "Montserrat-Bold",
                        color: const Color(0xFF6A5ACD)
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          TextButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SignUpScreen())
              );
            },
            child: const Text(
              "Don't have an Account ? SignUp here",
              style: TextStyle(color: Color(0xFF6A5ACD)),
            ),
          ),
        ],
      ),
    );
  }
}