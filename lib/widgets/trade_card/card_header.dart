
import 'package:flutter/material.dart';
import '../card_header/card_menu_button.dart';
import '../card_header/date_text.dart';
import '../card_header/profile_avatar.dart';
import 'package:flutter/material.dart';
import '../card_header/card_menu_button.dart';
import '../card_header/date_text.dart';
import '../card_header/profile_avatar.dart';

class CardHeader extends StatelessWidget {
  final bool showMenu;
  final String name;
  final String profileImage;
  final String date;
  final VoidCallback? onDelete;
  final double minWidthToShowDate = 300; // Adjust this threshold as needed

  const CardHeader({
    super.key,
    this.showMenu = false,
    required this.name,
    required this.profileImage,
    required this.date,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool showDate = constraints.maxWidth > minWidthToShowDate;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Row(
                children: [
                  ProfileAvatar(imagePath: profileImage),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showDate) DateText(date: date),
                if (showMenu)
                  CardMenuButton(
                    onDelete: onDelete ?? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Trade deleted')),
                      );
                    },
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}