import 'package:flutter/material.dart';

import '../../pages/notifications.dart';



class SearchBarWidget extends StatefulWidget {
  final List<Map<String, dynamic>> allCategories;
  final List<String> suggestions;
  final void Function(String) onQueryChanged;

  SearchBarWidget({
    required this.allCategories,
    required this.suggestions,
    required this.onQueryChanged,
  });

  @override
  _SearchBarWidget createState() => _SearchBarWidget();
}

class _SearchBarWidget extends State<SearchBarWidget> {
  String query = '';
  bool searchMode = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  SliverAppBar buildNormalAppBar() {
    return SliverAppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      expandedHeight: 300,
      pinned: true,
      centerTitle: true,
      collapsedHeight: 60,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final double percent = ((constraints.maxHeight - kToolbarHeight) /
              (300 - kToolbarHeight))
              .clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              FlexibleSpaceBar(
                centerTitle: true,
                title: Text(
                  "T R A D E O",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                background: Container(
                  color: Theme.of(context).colorScheme.primary,
                  child: Center(
                    child: Image.asset(
                      'assets/images/trade_panther_logo.png',
                      height: 170,
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 7 + (10 * percent),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: IconButton(
                        icon: Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            searchMode = true;
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: IconButton(
                        icon: Icon(Icons.notifications, color: Colors.white),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Notifications()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  SliverAppBar buildSearchAppBar() {
    return SliverAppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      iconTheme: const IconThemeData(color: Colors.white),
      expandedHeight: 300,
      pinned: true,
      centerTitle: false,
      collapsedHeight: 60,
      leading: IconButton(
        icon: Icon(Icons.arrow_back),
        onPressed: () {
          setState(() {
            query = '';
            searchMode = false;
          });
          _controller.clear();
          widget.onQueryChanged('');
        },
      ),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final double percent = ((constraints.maxHeight - kToolbarHeight) /
              (300 - kToolbarHeight))
              .clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              Container(color: Theme.of(context).colorScheme.primary),
              Positioned(
                left: 40,
                bottom: 10 + (15 * percent),
                right: 26,
                child: Row(
                  children: [
                    SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          onChanged: (value) {
                            setState(() {
                              query = value;
                            });
                            widget.onQueryChanged(value);
                          },
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: "Search...",
                            border: InputBorder.none,
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                              icon: Icon(Icons.clear),
                              onPressed: () {
                                _controller.clear();
                                setState(() {
                                  query = '';
                                });
                                widget.onQueryChanged('');
                              },
                            )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return searchMode ? buildSearchAppBar() : buildNormalAppBar();
  }
}