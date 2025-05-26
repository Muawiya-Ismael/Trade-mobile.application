import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trade_app/controllers/participation_suggestion_dialog_controller.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import '../models/item_model.dart';
import '../models/trade_card_model.dart';
import '../models/trade_items_model.dart';
import 'package:intl/intl.dart';
import '../repositories/trade_repository.dart';
import '../services/cloudinary_image_service.dart';
import '../widgets/dialog/confirmation_dialog.dart';

class CreateTradeController {
  final List<ParticipationSuggestionController> preferredItemsControllers = [];
  late final ParticipationSuggestionController yourItemController;
  final ImagePicker picker = ImagePicker();
  final formKey = GlobalKey<FormState>();
  final TextEditingController escrowAmount = TextEditingController();
  final ProfileDataController profileDataController = ProfileDataController();
  final TradeRepository _tradeRepository;
  final String categoryId;

  final CloudinaryImageService _cloudinaryService = CloudinaryImageService(
    'div0origu',
    'trades',
  );

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  CreateTradeController(this.categoryId, {required TradeRepository tradeRepository}):_tradeRepository = tradeRepository{
    yourItemController = ParticipationSuggestionController(items: const[],);
    addPreferredItemController();
  }

  void dispose() {
    yourItemController.dispose();
    for (final controller in preferredItemsControllers) {
      controller.dispose();
    }
    escrowAmount.dispose();
  }

  void addPreferredItemController() {
    preferredItemsControllers.add(ParticipationSuggestionController(items:const []));
  }

  void removePreferredItemController(int index) {
    preferredItemsControllers[index].dispose();
    preferredItemsControllers.removeAt(index);
  }

  Future<bool> onWillPop(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return ConfirmationDialog(
          title: "Discard Changes?",
          content: "Are you sure you want to go back? Any unsaved changes will be lost.",
          actionButtonName: "Discard",
          onConfirmed: () => Navigator.pop(context, true),
          cancelButtonName: "Stay",
        );
      },
    ) ??
        false;
  }

  Future<bool> submit() async {
    if (_isSubmitting) return false;
    if (formKey.currentState!.validate() &&
        yourItemController.validate() &&
        preferredItemsControllers.every((c) => c.validate())) {
      try {
        _isSubmitting = true;
        final trade = createTradeCard();
        await _tradeRepository.createTrade(await trade);
        return true;
      } catch (e) {
        debugPrint('Error creating trade: $e');
        return false;
      } finally {
        _isSubmitting = false;
      }
    }
    return false;
  }

  Future<List<String>> _uploadImages(List<File> selectedImages) async {
    final List<String> imageUrls = [];
    for (final image in selectedImages) {
      try {
        final imageUrl = await _cloudinaryService.uploadImage(image);
        imageUrls.add(imageUrl);
      } catch (e) {
        print('Error uploading image: $e');
      }
    }
    return imageUrls;
  }

  Future<TradeCardModel> createTradeCard() async{
    final yourItem = TradeItemModel(
      uid: profileDataController.currentUserId,
      name:yourItemController.itemTitleController.text.trim(),
      description: yourItemController.descriptionController.text.trim(),
      images: await _uploadImages(yourItemController.selectedImages),
    );

    final List<TradeItemModel> preferredItems = await Future.wait(
      preferredItemsControllers.map((controller) async {
        return TradeItemModel(
          uid: profileDataController.currentUserId,
          name: controller.itemTitleController.text.trim(),
          description: controller.descriptionController.text.trim(),
          images: await _uploadImages(controller.selectedImages),
        );
      }),
    );

    return TradeCardModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      uid: profileDataController.currentUserId,
      categoryId: categoryId,
      profileImage: 'assets/images/user.png',
      name: profileDataController.currentUserName,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      status: TradeStatus.pending,
      mortgaged: int.tryParse(escrowAmount.text.trim()) ?? 0,
      tradeItems: TradeItemsModel(
        mainItem: yourItem,
        optionItems: preferredItems,
        participatedItems: [],
      ),
    );
  }
}