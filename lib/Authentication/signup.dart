import 'package:flutter/material.dart';
import '../widgets/OrDivider.dart';
import '../widgets/textfields.dart';
import 'login.dart';

class SigUpPage extends StatefulWidget {
  const SigUpPage({super.key});

  @override
  State<SigUpPage> createState() => _SigUpPageState();
}

class _SigUpPageState extends State<SigUpPage> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController confirmPassword = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool privacyCheck = true;
  bool _obSecureText = true;

  void togglePasswordVisibility() {
    setState(() {
      _obSecureText = !_obSecureText;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (password.text != confirmPassword.text) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(backgroundColor: Colors.purple,content: Center(child: Text('Passwords do not match',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 16),))));
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignInPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // resizeToAvoidBottomInset: false,
      // backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 40, bottom: 10),
                child: Image.asset("assets/Slacklogo.png", width: 200),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: screenWidth * 0.90,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      const Text(
                        "Sign Up",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 15),

                      /// Name
                      CustomTextField(
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Name is required";
                          }
                          return null;
                        },
                        hintText: 'Enter full name',
                        perFixIcon: const Icon(Icons.person),
                        textController: name,
                        fillColor: Colors.purple.shade50,
                        borderColor: Colors.grey.shade400,
                        hintStyle: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 15),

                      /// Email
                      CustomTextField(
                        hintText: 'Enter your email',
                        perFixIcon: const Icon(Icons.email),
                        textController: email,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Email is required";
                          } else if (!value.contains("@")) {
                            return "Enter a valid email";
                          }
                          return null;
                        },
                        fillColor: Colors.purple.shade50,
                        borderColor: Colors.grey.shade400,
                        hintStyle: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 15),

                      /// Password
                      CustomTextField(
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                        hintText: 'Enter your password',
                        perFixIcon: const Icon(Icons.lock),
                        textController: password,
                        obscure: _obSecureText,
                        suFixIcon: IconButton(
                          onPressed: togglePasswordVisibility,
                          icon: Icon(
                            _obSecureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        fillColor: Colors.purple.shade50,
                        borderColor: Colors.grey.shade400,
                        hintStyle: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 15),

                      /// Confirm Password
                      CustomTextField(
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                        hintText: 'Confirm password',
                        perFixIcon: const Icon(Icons.lock),
                        textController: confirmPassword,
                        obscure: _obSecureText,
                        suFixIcon: IconButton(
                          onPressed: togglePasswordVisibility,
                          icon: Icon(
                            _obSecureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        fillColor: Colors.purple.shade50,
                        borderColor: Colors.grey.shade400,
                        hintStyle: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 10),


                      /// Terms & Checkbox
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Checkbox(
                            shape: const CircleBorder(),
                            activeColor: Colors.purple,
                            checkColor: Colors.white,
                            value: privacyCheck,
                            onChanged: (bool? value) {
                              setState(() {
                                privacyCheck = value ?? false;
                              });
                            },
                          ),
                          RichText(
                            text: TextSpan(
                              text: "Terms of service ",
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                const TextSpan(
                                  text: "and ",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.deepPurple,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                  text: "Privacy Policy",
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      /// Sign Up Button
                      SizedBox(
                        height: 50,
                        width: screenWidth * 0.90,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8E24AA),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _submitForm,
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const OrDivider(),

              /// Already have an account?
              Container(
                margin: const EdgeInsets.only(bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an Account? ",
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignInPage(),
                          ),
                        );
                      },
                      child: const Text(
                        " Log In",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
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
    );
  }
}
