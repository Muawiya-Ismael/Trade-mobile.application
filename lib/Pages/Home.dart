import 'package:flutter/material.dart';
import '../widgets/SearchBar.dart' as widgets;

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:widgets.SearchBar(),
      body: Center(child: Text('Home')),
    );
  }
}