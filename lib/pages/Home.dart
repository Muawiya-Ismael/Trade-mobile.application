import 'package:flutter/material.dart';
import 'package:trade_app/controllers/category_cards_controller.dart';
import 'package:trade_app/widgets/category_card/category_cards_widget.dart';

import '../widgets/app_bar/home_app_bar.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ScrollController _scrollController = ScrollController();
  final CategoryCardController _categoryCardController =
  CategoryCardController();
  List<Map<String, dynamic>> _allCategories = [];
  List<Map<String, dynamic>> _filteredCategories = [];

  void loadCategories() async {
    final categories = await _categoryCardController.getAll();
    setState(() {
      _allCategories = categories;
      _filteredCategories = categories;
    });
  }

  void _filterCategories(String query) {
    final filtered =
    _allCategories.where((category) {
      final title = category['title'].toString().toLowerCase();
      return title.contains(query.toLowerCase());
    }).toList();

    setState(() {
      _filteredCategories = filtered;
    });
  }

  @override
  void initState() {
    super.initState();
    loadCategories();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.jumpTo(300);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SearchBarWidget(
            allCategories: _allCategories,
            suggestions: _allCategories.map((c) => c['title'].toString()).toList(),
            onQueryChanged: _filterCategories,
          ),
          CategoryCards(allCategories: _filteredCategories),
        ],
      ),
    );
  }

}