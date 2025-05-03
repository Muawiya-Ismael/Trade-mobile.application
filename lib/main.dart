import 'package:flutter/material.dart';
import 'theme.dart'; // Make sure this matches the actual path
import 'pages/profile_management_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final materialTheme = MaterialTheme(Typography.material2021().black);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile UI',
      theme: materialTheme.light(),
      darkTheme: materialTheme.dark(),
      themeMode: ThemeMode.system, // Supports light/dark based on OS
      home: ProfileManagementPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
