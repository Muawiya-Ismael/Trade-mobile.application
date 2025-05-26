
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class IconToggleButton extends StatefulWidget {
  final IconData iconOff;
  final IconData iconOn;
  final bool isToggle;
  final bool initialState;
  final VoidCallback? onPressed;
  final String? tooltip;

  const IconToggleButton({
    super.key,
    required this.iconOff,
    required this.iconOn,
    this.isToggle = true,
    this.initialState = false,
    this.onPressed,
    this.tooltip,
  });

  @override
  State<IconToggleButton> createState() => _IconToggleButtonState();
}

class _IconToggleButtonState extends State<IconToggleButton> {
  late bool isActive;

  @override
  void initState() {
    super.initState();
    isActive = widget.initialState;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: widget.tooltip??"",
      waitDuration: const Duration(milliseconds: 400),
      child: ElevatedButton(
        onPressed: () {
          if (widget.isToggle) {
            setState(() {
              isActive = !isActive;
            });
          }
          widget.onPressed?.call();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
        ),
        child: Icon(
          isActive ? widget.iconOn : widget.iconOff,
          size: 24,
        ),
      ),
    );
  }
}

