import 'package:flutter/material.dart';
import '../../pages/create_trade_page.dart';

class InCategoryAppbarWidget extends StatefulWidget {
  final List<String> suggestions;
  final void Function(String) onQueryChanged;
  final String categoryId;
  final VoidCallback? onTradeCreated;
  final TextEditingController controller;

  InCategoryAppbarWidget({
    required this.suggestions,
    required this.onQueryChanged,
    required this.categoryId,
    this.onTradeCreated,
    required this.controller,

  });

  @override
  _SearchBarWidget createState() => _SearchBarWidget();
}

class _SearchBarWidget extends State<InCategoryAppbarWidget> {
  String query = '';
  bool searchMode = false;

  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  SliverAppBar buildNormalAppBar() {
    return SliverAppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      pinned: true,
      centerTitle: true,
      collapsedHeight: 60,
      expandedHeight: 300,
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
                          icon: Icon(Icons.add, color: Colors.white),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreateTradePage(categoryId: widget.categoryId),
                              ),
                            );
                            if (result == true) {
                              widget.onTradeCreated?.call();
                            }
                          }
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
          widget.controller.clear();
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
                          controller: widget.controller,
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
                                widget.controller.clear();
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