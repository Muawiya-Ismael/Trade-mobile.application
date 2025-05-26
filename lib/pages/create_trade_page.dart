import 'package:flutter/material.dart';
import '../../controllers/participation_suggestion_dialog_controller.dart';
import '../controllers/create_trade_controller.dart';
import '../services/firebase_trade_service.dart';
import '../widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../widgets/trade_participation_suggestion_dialog/image_picker_section.dart';
import '../widgets/trade_participation_suggestion_dialog/item_selector.dart';

class CreateTradePage extends StatefulWidget {
  final String categoryId;
  const CreateTradePage({super.key, required this.categoryId});

  @override
  State<CreateTradePage> createState() => _CreateTradePageState();
}

class _CreateTradePageState extends State<CreateTradePage> {

  late final CreateTradeController _controller;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller = CreateTradeController(
      tradeRepository: FirebaseTradeService(),
      widget.categoryId,
    );
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _controller.onWillPop(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Create a Trade"),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Form(
              key: _controller.formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 10),
                    _buildEscrowSection(context),
                    const SizedBox(height: 10),
                     Divider(
                      color: Theme.of(context).colorScheme.inverseSurface,
                      thickness: 1,
                    ),
                    const SizedBox(height: 10),
                    _buildYourItemSection(context),
                    const SizedBox(height: 10),
                    Divider(
                      color: Theme.of(context).colorScheme.inverseSurface,
                      thickness: 1,
                    ),
                    const SizedBox(height: 10),
                    _buildPreferredItemsSection(context),
                    const SizedBox(height: 20),
                    _buildSubmitButtonSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEscrowSection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Trade Money Escrow", style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          )),
          SizedBox(
            width: 100,
            child: TextFormField(
              controller: _controller.escrowAmount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: "\$",
                labelText: "Amount",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.info_outline,
                size: 48, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                "This system is designed to hold and protect funds during a peer-to-peer trade, "
                    "ensuring both parties are secure until both confirm the trade was successful.",
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ]
    );
  }
  Widget _buildYourItemSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Your Item", style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        )),
        const SizedBox(height: 10),
        ItemSelector(
          isSuggestionMode: true,
          items: const [],
          selectedItem: _controller.yourItemController.selectedItem,
          onItemSelected: (item) => setState(() => _controller.yourItemController.selectedItem = item),
          suggestionController: _controller.yourItemController.itemTitleController,
          errorText: _controller.yourItemController.itemError,
        ),
        const SizedBox(height: 16),
        ImagePickerSection(
          selectedImages: _controller.yourItemController.selectedImages,
          onPickImages: () async {
            await _controller.yourItemController.pickImages(_controller.picker);
            setState(() {});
          },

          onRemoveImage: (index) {
            _controller.yourItemController.selectedImages.removeAt(index);
            if (_controller.yourItemController.selectedImages.isEmpty) {
              _controller.yourItemController.imageError =
              "Please add at least one image";
            }
            setState(() {});
          },
          onClearAll: () {
            _controller.yourItemController.selectedImages.clear();
            _controller.yourItemController.imageError =
            "Please add at least one image";
            setState(() {});
          },
          errorText: _controller.yourItemController.imageError,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _controller.yourItemController.descriptionController,
          maxLines: null,
          minLines: 1,
          decoration: InputDecoration(
            labelText: "Description",
            errorText: _controller.yourItemController.descriptionError,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a description for your item';
            }
            return null;
          },
        ),
      ],
    );
  }
  Widget _buildPreferredItemsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Preferred Item\\s to Trade with",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            )),
        const SizedBox(height: 10),
        Column(
          children: [
            for (int i = 0; i < _controller.preferredItemsControllers.length; i++)
              _buildPreferredItemSection(i, _controller.preferredItemsControllers[i]),
          ],
        ),
        const SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              onPressed: () {
                _controller.addPreferredItemController();
                setState(() {});
              },
              icon: const Icon(Icons.add),
              label: const Text("Add Another Item Option"),
            ),
          ],
        ),
      ],
    );
  }
  Widget _buildPreferredItemSection(int index, ParticipationSuggestionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text("Preferred Items options ${index + 1}",
                  style: Theme.of(context).textTheme.titleSmall),
            ),
            if (_controller.preferredItemsControllers.length > 1)
              IconButton(
                icon: const Icon(Icons.delete_forever),
                color: Colors.redAccent,
                onPressed: () {
                  _controller.removePreferredItemController(index);
                  setState(() {});
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        ItemSelector(
          isSuggestionMode: true,
          items: const [],
          selectedItem: controller.selectedItem,
          onItemSelected: (item) => setState(() => controller.selectedItem = item),
          suggestionController: controller.itemTitleController,
          errorText: controller.itemError,
        ),
        const SizedBox(height: 16),
        ImagePickerSection(
          selectedImages: controller.selectedImages,
          onPickImages: () async {
            await controller.pickImages(_controller.picker);
            setState(() {});
          },
          onRemoveImage: (imageIndex) {
            controller.selectedImages.removeAt(imageIndex);
            if (controller.selectedImages.isEmpty) {
              controller.imageError = "Please add at least one image";
            }
            setState(() {});
          },
          onClearAll: () {
            controller.selectedImages.clear();
            controller.imageError = "Please add at least one image";
            setState(() {});
          },
          errorText: controller.imageError,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: controller.descriptionController,
          maxLines: null,
          minLines: 1,
          decoration: InputDecoration(
            labelText: "Description",
            errorText: controller.descriptionError,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a description for this preferred item';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
  Widget _buildSubmitButtonSection() {
    return FilledButton(
      onPressed: _isSubmitting
          ? null
          : () async {
        setState(() => _isSubmitting = true);
        if (await _controller.submit()) {
          Navigator.pop(context, true);
          SuccessfulConfirmationMassage.show(
              context,
              "Trade created successfully!"
          );
        } else {
          setState(() => _isSubmitting = false);
        }
      },
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: _isSubmitting
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      )
          : const Text("Create Trade"),
    );
  }
}