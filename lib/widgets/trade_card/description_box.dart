import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/item_model.dart';
import '../../pages/trade_item_details_page.dart';

class DescriptionBox extends StatelessWidget {
  final int mortgaged;
  final String description;
  final VoidCallback? onTap;

  const DescriptionBox({
    super.key,
    required this.mortgaged,
    required this.description, // Add to required parameters
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap ,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ),
            if (mortgaged != 0) ...[
              const SizedBox(width: 8),
              IntrinsicWidth(
                child: Text(
                  "\$$mortgaged",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}