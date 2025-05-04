import 'package:flutter/material.dart';
import '../controllers/google_auth_controller.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
            onPressed: () async {
              await UserController.signOut();
              if (mounted) {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (context) => const GoogleLoginPage(),
                ));
              }
            },
            child: const Text("Logout")),
      ),
    );
  }
}