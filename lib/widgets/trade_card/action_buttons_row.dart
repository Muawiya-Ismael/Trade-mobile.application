import 'package:flutter/material.dart';
import '../Buttons/icon_toggle_button.dart';

class ActionButtonsRow extends StatelessWidget {
  const ActionButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrowScreen = constraints.maxWidth < 200;

        // Define all buttons once
        final favoriteButton = const IconToggleButton(
          iconOff: Icons.star_border,
          iconOn: Icons.star,
          tooltip: "Add to favorites",
        );

        final suggestionButton = IconToggleButton(
          iconOff: Icons.add,
          iconOn: Icons.add,
          isToggle: false,
          onPressed: () => print("Option suggestion button pressed"),
          tooltip: "Suggest a new trade option",
        );

        final participateButton = const IconToggleButton(
          iconOff: Icons.radio_button_unchecked,
          iconOn: Icons.radio_button_checked,
          tooltip: "Participate in this trade",
        );

        // Action buttons group
        final actionButtons = Row(
          children: [
            suggestionButton,
            const SizedBox(width: 10),
            participateButton,
          ],
        );

        return isNarrowScreen
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: favoriteButton),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: actionButtons),
          ],
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [favoriteButton, actionButtons],
        );
      },
    );
  }
}