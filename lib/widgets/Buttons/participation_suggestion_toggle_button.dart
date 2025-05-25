import 'package:flutter/material.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import 'package:trade_app/widgets/trade_participation_suggestion_dialog/participation_suggestion_dialog.dart';
import '../../controllers/profile_data_controller.dart';
import '../../controllers/trades_page_controller.dart';
import '../../models/item_model.dart';
import 'icon_toggle_button.dart';

class ParticipationSuggestionToggleButton extends StatefulWidget {
  final IconData iconOn;
  final IconData iconOff;
  final String tooltip;
  final List<TradeItemModel> items;
  final bool isSuggestionMode;
  final String tradeId;
  final TradePageController tradePageController;
  final num? mortgaged;


  const ParticipationSuggestionToggleButton({
    super.key,
    required this.iconOn,
    required this.iconOff,
    required this.tooltip,
    required this.items,
    this.isSuggestionMode = false,
    required this.tradeId,
    required this.tradePageController,
    this.mortgaged,
  });

  @override
  State<ParticipationSuggestionToggleButton> createState() => _ParticipationSuggestionToggleButtonState();
}

class _ParticipationSuggestionToggleButtonState extends State<ParticipationSuggestionToggleButton> {
  final ProfileDataController profileDataController = ProfileDataController();

  bool _isActive = false;
  bool _isCheckingParticipation = false;

  @override
  void initState() {
    super.initState();
    _checkParticipationStatus();
  }

  Future<void> _checkParticipationStatus() async {
    if (_isCheckingParticipation) return;

    setState(() => _isCheckingParticipation = true);
    try {
      final isParticipated = await widget.tradePageController.checkTradeParticipation(widget.tradeId);
      setState(() => _isActive = isParticipated);
    } catch (e) {
      debugPrint('Error checking participation: $e');
    } finally {
      setState(() => _isCheckingParticipation = false);
    }
  }

  Future<void> _performWithdrawal() async {
    try {
      setState(() => _isCheckingParticipation = true);
      await widget.tradePageController.withdrawFromTrade(widget.tradeId);
      setState(() => _isActive = false);
      if (mounted) {
        SuccessfulConfirmationMassage.show(context, "Participation cancelled successfully!");
      }
    } catch (e) {
      if (mounted) {
        ErrorConfirmationMassage.show(context, "Error cancelling participation: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingParticipation = false);
      }
    }
  }

  Future<void> _handleButtonPress() async {
    if (_isActive && !widget.isSuggestionMode) {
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
              onPressed: () async {
                Navigator.of(context).pop(true);
                if(widget.mortgaged != null){
                  profileDataController.adjustBalance(widget.mortgaged!.toDouble());
                }
                await _performWithdrawal();
                // try {
                //   Navigator.pop(context, true);
                //   await widget.tradePageController.withdrawFromTrade(
                //     widget.tradeId,
                //   );
                //   SuccessfulConfirmationMassage.show(context, "Participation cancelled successfully!");
                // } catch (e) {
                //   Navigator.pop(context, false);
                //   ErrorConfirmationMassage.show(context, "Error cancelling participation: $e");
                // }
              },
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
        tradeId:widget.tradeId,
        tradePageController: widget.tradePageController,
        mortgaged: widget.mortgaged,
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