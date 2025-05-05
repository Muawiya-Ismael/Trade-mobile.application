
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../Buttons/icon_toggle_button.dart';

class ActionButtonsRow extends StatelessWidget {
  const ActionButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const IconToggleButton(
          iconOff: Icons.star_border,
          iconOn: Icons.star,
          tooltip: "Add to favorites",
        ),
        Row(
          children: [
            IconToggleButton(
              iconOff: Icons.add,
              iconOn: Icons.add,
              isToggle: false,
              onPressed: () {
                print("Option suggestion button pressed");
              },
              tooltip: "Suggest a new trade option",
            ),
            const SizedBox(width: 10),
            const IconToggleButton(
              iconOff: Icons.radio_button_unchecked,
              iconOn: Icons.radio_button_checked,
              tooltip: "Participate in this trade",
            ),
          ],
        )
      ],
    );
  }
}