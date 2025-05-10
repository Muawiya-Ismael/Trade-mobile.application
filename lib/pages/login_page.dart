import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../controllers/google_auth_controller.dart';
import 'home_page.dart';


class GoogleLoginPage extends StatefulWidget {
  const GoogleLoginPage({super.key});

  @override
  State<GoogleLoginPage> createState() => _GoogleLoginPageState();
}

class _GoogleLoginPageState extends State<GoogleLoginPage> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme.bodyLarge;
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: Center(
          child: FilledButton.tonalIcon(
            onPressed: () async {
              try {
                final user = await UserController.loginWithGoogle();
                if (user != null && mounted) {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                      builder: (context) => const HomePage()));
                }
              } on FirebaseAuthException catch (error) {
                print(error.message);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                      error.message ?? "Something went wrong",
                    )));
              } catch (error) {
                print(error);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                      error.toString(),
                    )));
              }
            },
            // icon: Image.asset(
            //   'assets/Google-Symbol-300x300.png',
            //   height: 24,
            //   width: 24,
            // ),
            label: const Text("Sign in with Google"),
          ),
        ),
      ),
    );
  }
}