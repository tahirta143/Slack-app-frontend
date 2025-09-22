import 'package:flutter/material.dart';
import '../../widgets/textfields.dart';
import '../login.dart';

class UpdatePassword extends StatefulWidget {
  const UpdatePassword({super.key});

  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> {
  final TextEditingController _pass1 = TextEditingController();
  final TextEditingController _pass2 = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool _obscure = true;

  void toggleEye() {
    setState(() {
      _obscure = !_obscure;
    });
  }

  void _submitForm() {
    if (formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.purple,
          content: Center(
            child: Text(
              'Successfully updated',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignInPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  "Set New Password",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Create a new password and please\nensure it should be different\nfrom previous one",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 30),

                // Password Field 1
                CustomTextField(
                  hintText: 'Enter your new password',
                  perFixIcon: const Icon(Icons.lock_outline),
                  obscure: _obscure,
                  suFixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: toggleEye,
                  ),
                  textController: _pass1,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                  fillColor: Colors.purple.shade50,
                  borderColor: Colors.grey.shade400,
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 15),

                // Password Field 2
                CustomTextField(
                  hintText: 'Re-enter your password',
                  perFixIcon: const Icon(Icons.lock_outline),
                  obscure: _obscure,
                  suFixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: toggleEye,
                  ),
                  textController: _pass2,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return "Password must be at least 6 characters";
                    } else if (_pass1.text != _pass2.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                  fillColor: Colors.purple.shade50,
                  borderColor: Colors.grey.shade400,
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 25),

                // Update Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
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
                      "Update Password",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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
  }
}
