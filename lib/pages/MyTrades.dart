import 'package:flutter/material.dart';

class MyTrades extends StatelessWidget {
  const MyTrades({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:  Text('My Trades'),),
      body: Center(child: Text('My Trades')),
    );
  }
}