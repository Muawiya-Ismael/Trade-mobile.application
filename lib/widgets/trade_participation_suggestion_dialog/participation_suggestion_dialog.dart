import 'package:flutter/material.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../../controllers/participation_suggestion_dialog_controller.dart';
import '../../controllers/trades_page_controller.dart';
import '../../models/item_model.dart';
import 'package:image_picker/image_picker.dart';
import 'image_picker_section.dart';
import 'item_selector.dart';

class ParticipationSuggestionDialog extends StatefulWidget {
  final List<TradeItemModel> items;
  final bool isSuggestionMode;
  final String submitButtonText;
  final String tradeId;
  final TradePageController tradePageController;
  final num? mortgaged;

  const ParticipationSuggestionDialog({
    super.key,
    required this.items,
    this.isSuggestionMode = false,
    this.submitButtonText = "Submit Participation",
    required this.tradePageController,
    required this.tradeId,
    this.mortgaged,
  });

  @override
  State<ParticipationSuggestionDialog> createState() => _ParticipationSuggestionDialogState();
}

class _ParticipationSuggestionDialogState extends State<ParticipationSuggestionDialog> {
  late final ParticipationSuggestionController _controller;
  final ProfileDataController profileDataController = ProfileDataController();
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  bool _isClicked = false;

  @override
  void initState() {
    super.initState();
    _controller = ParticipationSuggestionController(
      items: widget.items,
      isSuggestionMode: widget.isSuggestionMode,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() async{
      if (_controller.validate()) {
        try {
          _isClicked = true;
          setState(() {});
          final newItem = _controller.createItem();
          final success =widget.isSuggestionMode ? await widget.tradePageController.suggestItem(await newItem, widget.tradeId):await widget.tradePageController.participateInTrade(await newItem, widget.tradeId);
          if(widget.mortgaged != null){
            profileDataController.adjustBalance(-widget.mortgaged!.toDouble());
          }

          if (success) {
            Navigator.pop(context, true);
            SuccessfulConfirmationMassage.show(context, widget.isSuggestionMode ? "Trade suggestion submitted successfully" : "Participation submitted successfully",);
          }
        } catch (e) {
          ErrorConfirmationMassage.show(
            context, widget.isSuggestionMode ? "Failed to submit participation: ${e.toString()}" : "Failed to suggest item: ${e.toString()}",
          );
        }
        finally {
          _isClicked = false;
        }
      } else {
        setState(() {});
      }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                ItemSelector(
                  isSuggestionMode: widget.isSuggestionMode,
                  items: widget.items,
                  selectedItem: _controller.selectedItem,
                  onItemSelected: (item) => setState(() => _controller.selectedItem = item),
                  suggestionController: _controller.itemTitleController,
                  errorText: _controller.itemError,
                ),
                const SizedBox(height: 16),
                ImagePickerSection(
                  selectedImages: _controller.selectedImages,
                  onPickImages: () async {
                    await _controller.pickImages(_picker);
                    setState(() {});
                  },
                  onRemoveImage: (index) {
                    _controller.selectedImages.removeAt(index);
                    if (_controller.selectedImages.isEmpty) {
                      _controller.imageError = "Please add at least one image";
                    }
                    setState(() {});
                  },
                  onClearAll: () {
                    _controller.selectedImages.clear();
                    _controller.imageError = "Please add at least one image";
                    setState(() {});
                  },
                  errorText: _controller.imageError,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _controller.descriptionController,
                  maxLines: null,
                  minLines: 1,
                  decoration: InputDecoration(
                    labelText: "Description",
                    errorText: _controller.descriptionError,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:_isClicked
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Text(widget.submitButtonText),

                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
