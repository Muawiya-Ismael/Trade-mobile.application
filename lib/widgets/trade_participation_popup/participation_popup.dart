import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

import '../../models/item_model.dart';
class ParticipationPopUp extends StatefulWidget {
  final List<TradeItemModel> items;

  const ParticipationPopUp({super.key, required this.items});

  @override
  State<ParticipationPopUp> createState() => _ParticipationPopUpState();
}

class _ParticipationPopUpState extends State<ParticipationPopUp> {
  TradeItemModel? selectedItem;
  List<String> selectedImages = [];
  final TextEditingController _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty) {
      selectedItem = widget.items[0];
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitParticipation(BuildContext context) {
    final hasImage = selectedImages.isNotEmpty;
    final hasDescription = _descriptionController.text.trim().isNotEmpty;

    // Close popup immediately
    Navigator.pop(context);

    // Show appropriate error messages
    if (!hasImage && !hasDescription) {
      _showError("You must add at least one image or a description");
    } else if (!hasImage) {
      _showError("You must add at least one image");
    } else if (!hasDescription) {
      _showError("You must add a description");
    } else {
      // Success case
      debugPrint("Submitted with: "
          "\nItem: ${selectedItem?.name}"
          "\nImages: $selectedImages"
          "\nDescription: ${_descriptionController.text}");
    }
  }

  void _showError(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Flushbar(
        message: message,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red.shade400,
        margin: const EdgeInsets.all(8),
        borderRadius: BorderRadius.circular(8),
        flushbarPosition: FlushbarPosition.TOP,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      ).show(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenSize.width * 0.9,
          maxHeight: screenSize.height * 0.8,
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

                // Dropdown for item options
                DropdownButtonFormField<TradeItemModel>(
                  value: selectedItem,
                  decoration: InputDecoration(
                    labelText: "Item options",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  items: widget.items.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(
                        item.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (item) {
                    setState(() {
                      selectedItem = item;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Image selection button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        selectedImages = ["image1.png"]; // Directly add image
                      });
                    },
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text("Insert Images"),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16,
                        color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        "First image selected will be the main image",
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),

                if (selectedImages.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedImages.map((image) {
                      return Chip(
                        label: Text(image),
                        onDeleted: () {
                          setState(() {
                            selectedImages.remove(image);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 16),

                // Dynamic description field
                LayoutBuilder(
                  builder: (context, constraints) {
                    return TextFormField(
                      controller: _descriptionController,
                      maxLines: null, // Allows growing
                      minLines: 1,    // Starts with one line
                      decoration: InputDecoration(
                        hintText: "Add description...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      onChanged: (value) {
                        // Triggers rebuild to adjust height
                        setState(() {});
                      },
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Submit button
                FilledButton(
                  onPressed: () => _submitParticipation(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("Submit Participation"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}