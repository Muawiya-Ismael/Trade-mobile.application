import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DateText extends StatelessWidget {
  final String date;

  const DateText({
    super.key,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      date,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.secondary,
      ),
    );
  }
}