import 'package:flutter/material.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import 'package:trade_app/widgets/trade_participation_suggestion_dialog/participation_suggestion_dialog.dart';
import '../../models/item_model.dart';
import 'icon_toggle_button.dart';

class ParticipationSuggestionToggleButton extends StatefulWidget {
  final IconData iconOn;
  final IconData iconOff;
  final String tooltip;
  final List<TradeItemModel> items;
  final bool isSuggestionMode;

  const ParticipationSuggestionToggleButton({
    super.key,
    required this.iconOn,
    required this.iconOff,
    required this.tooltip,
    required this.items,
    this.isSuggestionMode = false,
  });

  @override
  State<ParticipationSuggestionToggleButton> createState() => _ParticipationSuggestionToggleButtonState();
}

class _ParticipationSuggestionToggleButtonState extends State<ParticipationSuggestionToggleButton> {
  bool _isActive = false;

  Future<void> _handleButtonPress() async {
    if (_isActive) {
      final shouldCancel = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Cancellation'),
          content: const Text('Are you sure you want to cancel your participation?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes'),
            ),
          ],
        ),
      ) ?? false;

      if (shouldCancel) {
        setState(() => _isActive = false);
      }
      return;
    }

    final success = await showDialog<bool>(
      context: context,
      builder: (context) => ParticipationSuggestionDialog(
        items: widget.items,
        isSuggestionMode: widget.isSuggestionMode,
        submitButtonText: widget.isSuggestionMode ? "Suggest Item" : "Participate",
      ),
    ) ?? false;

    if (success) {
      setState(() => _isActive = true);
      SuccessfulConfirmationMassage.show(context, widget.isSuggestionMode ? "Suggestion sent!":"Participation successful!");
    }
  }

  @override
  Widget build(BuildContext context) {

    return IconToggleButton(
      iconOff: _isActive ? widget.iconOn : widget.iconOff,
      iconOn: _isActive ? widget.iconOn : widget.iconOff,
      initialState: _isActive,
      onPressed: _handleButtonPress,
      tooltip: widget.tooltip,
    );
  }
}