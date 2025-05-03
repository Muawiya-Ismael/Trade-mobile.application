import 'package:flutter/material.dart';
import 'util.dart';
import 'theme.dart';
import 'pages/logIn.dart'; // Import your login page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = View.of(context).platformDispatcher.platformBrightness;

    // Use with Google Fonts package to use downloadable fonts
    TextTheme textTheme = createTextTheme(context, "Roboto", "Poppins");

    MaterialTheme theme = MaterialTheme(textTheme);
    return MaterialApp(
      title: 'Flutter Login Demo',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: brightness == Brightness.light ? theme.light() : theme.dark(),
      home: const LoginPage(), // Set LoginPage as the home page
    );
  }
}