import 'package:flutter/material.dart';

import '../pages/create_trade_page.dart';

class SearchBar extends StatefulWidget implements PreferredSizeWidget {
  final VoidCallback? onTradeCreated;
  final List<String> suggestions;
  final void Function(String) onQueryChanged;
  final String categoryId;

  const SearchBar({
    super.key,
    this.onTradeCreated,
    required this.suggestions,
    required this.onQueryChanged,
    required this.categoryId,
  });

  @override
  State<SearchBar> createState() => _SearchBarState();

  @override
  Size get preferredSize => const Size.fromHeight(70);
}

class _SearchBarState extends State<SearchBar> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return AppBar(

      toolbarHeight: 70,
      backgroundColor: Theme.of(context).colorScheme.primary,
      title: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 5.5),
              child: SearchAnchor.bar(
                barHintText: 'Search...',
                isFullScreen: false,
                suggestionsBuilder: (
                    BuildContext context,
                    SearchController controller,
                    ) {
                  widget.onQueryChanged(controller.text);

                  final filteredSuggestions = widget.suggestions
                      .where((title) => title
                      .toLowerCase()
                      .contains(controller.text.toLowerCase()))
                      .toList();

                  return filteredSuggestions.map((suggestion) {
                    return ListTile(
                      title: Text(suggestion),
                      onTap: () {
                        setState(() {
                          query = suggestion;
                        });
                        widget.onQueryChanged(suggestion);
                        controller.closeView(suggestion);
                      },
                    );
                  }).toList();
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: IconButton(
              icon: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(7),
                child: Icon(
                  Icons.notifications_outlined,
                  size: 30,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              onPressed: () {
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: IconButton(
              icon: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(7),
                child: Icon(
                  Icons.add,
                  size: 30,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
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
    );
  }
}