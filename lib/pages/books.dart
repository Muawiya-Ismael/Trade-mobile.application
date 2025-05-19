import 'package:flutter/material.dart';
import '../widgets/SingleCategoryAppbar.dart' as widgets;

class Books extends StatefulWidget {
  const Books({super.key});

  @override
  State<Books> createState() => _BooksCategoryState();
}

class _BooksCategoryState extends State<Books> {
  List<String> suggestions = [
    'Science Fiction',
    'Fantasy',
    'Mystery',
    'History',
    'Romance',
    'Horror',
  ];

  String searchQuery = '';

  void handleQueryChanged(String query) {
    setState(() {
      searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widgets.SearchBar(
        categoryId: 'books',
        suggestions: suggestions,
        onQueryChanged: handleQueryChanged,
      ),
      body: Center(
        child: Text(
          'Trade Category',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
