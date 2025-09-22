import 'package:flutter/material.dart';
import 'package:slack/Authentication/forget/password.dart';
import '../../widgets/textfields.dart';

class Forgetting extends StatefulWidget {
  const Forgetting({super.key});

  @override
  State<Forgetting> createState() => _ForgettingState();
}

class _ForgettingState extends State<Forgetting> {
  final TextEditingController _forget = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void _submitForm() {
    if (formKey.currentState!.validate()) {
      String enterText = _forget.text;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => Password(receivedText: enterText),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;

    return Scaffold(
      // backgroundColor: Colors.white,
      // resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 40, bottom: 10),
                  child: Image.asset("assets/Slacklogo.png", width: 200),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Forget Password",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Please enter your email to reset your password",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 32),
                Form(
                  key: formKey,
                  child: CustomTextField(
                    hintText: 'Enter your email',
                    perFixIcon: const Icon(Icons.email_outlined),
                    textController: _forget,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Email is required";
                      } else if (!value.contains("@")) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                    fillColor: Colors.purple.shade50,
                    borderColor: Colors.grey.shade300,
                    hintStyle: const TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      "Send Reset Link",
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
