import 'package:flutter/material.dart';
import '../widgets/SearchBar.dart' as widgets;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/CategoryCard.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _allCategories = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final snapshot = await _firestore.collection("Categories").get();
    setState(() {
      _allCategories = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = _query.isEmpty
        ? _allCategories
        : _allCategories
        .where((cat) =>
        (cat['title'] ?? '')
            .toString()
            .toLowerCase()
            .contains(_query.toLowerCase()))
        .toList();

    final categoryTitles = _allCategories
        .map((cat) => cat['title']?.toString() ?? '')
        .toList();

    return Scaffold(
      appBar: widgets.SearchBar(
        suggestions: categoryTitles,
        onQueryChanged: (q) => setState(() => _query = q),
      ),
      body: _allCategories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : filteredCategories.isEmpty
          ? const Center(child: Text('No matching categories.'))
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          childAspectRatio: 1,
        ),
        itemCount: filteredCategories.length,
        itemBuilder: (context, index) {
          final category = filteredCategories[index];
          final title = category['title'] ?? 'No Title';
          final bgImage = category['bgImage'] ?? '';
          final href = category['href'] ?? '/home';

          return CategoryCard(title: title, bgImage: bgImage, href: href);
        },
      ),
    );
  }
}
