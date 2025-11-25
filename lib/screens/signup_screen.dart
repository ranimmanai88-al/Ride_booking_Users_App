import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../widgets/custom_text_field.dart';
import '../widgets/form_validator.dart';
import '../widgets/loading_dialog.dart';
import '../widgets/snackbar.dart';
import '../database_helper.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  signupFormValidation() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty) {
      displaySnackBar("All fields are required.", context);
    } else if (!FormValidator.isValidName(name)) {
      displaySnackBar("Name must be at least 3 characters.", context);
    } else if (!FormValidator.isValidPhone(phone)) {
      displaySnackBar("Phone number must be at least 8 digits.", context);
    } else if (!FormValidator.isValidEmail(email)) {
      displaySnackBar("Invalid email format.", context);
    } else if (!FormValidator.isValidPassword(password)) {
      displaySnackBar("Password must be at least 6 characters.", context);
    } else {
      createUserAccount();
    }
  }

  void createUserAccount() async {
    showDialog(
        context: context,
        builder: (BuildContext context) => LoadingDialog()
    );

    try {
      // Vérifier si l'email existe déjà
      final existingUser = await _databaseHelper.getUserByEmail(emailController.text.trim());

      if (existingUser != null) {
        displaySnackBar("Email already exists", context);
        Navigator.pop(context);
        return;
      }

      Map<String, dynamic> userData = {
        "id": _uuid.v4(),
        "email": emailController.text.trim(),
        "name": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "password": passwordController.text.trim(),
      };

      await _databaseHelper.insertUser(userData);

      displaySnackBar("Your Account created successfully. Please Login Now", context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (c) => const LoginScreen()),
      );

    } catch (error) {
      displaySnackBar("Registration failed: $error", context);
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

          Text(
            "Create New Account as user",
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
                  controller: nameController,
                  label: "User Name",
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 20),

                CustomTextField(
                  controller: phoneController,
                  label: "User Phone",
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 20),

                CustomTextField(
                  controller: emailController,
                  label: "User Email",
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 20),

                CustomTextField(
                  controller: passwordController,
                  label: "User Password",
                  isPassword: true,
                ),

                const SizedBox(height: 50),

                ElevatedButton(
                  onPressed: signupFormValidation,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    backgroundColor: const Color(0xFFE8EAF6),
                  ),
                  child: Text(
                    "Create Account",
                    style: TextStyle(
                        fontSize: 18,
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
                  MaterialPageRoute(builder: (c) => const LoginScreen())
              );
            },
            child: const Text(
              "Already have an Account ? Login here",
              style: TextStyle(color: Color(0xFF6A5ACD)),
            ),
          ),
        ],
      ),
    );
  }
}