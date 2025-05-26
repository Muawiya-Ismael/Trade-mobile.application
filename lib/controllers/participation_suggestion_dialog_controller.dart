import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import '../models/item_model.dart';
import '../services/cloudinary_image_service.dart';

class ParticipationSuggestionController {
  final List<TradeItemModel> items;
  final bool isSuggestionMode;
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController itemTitleController = TextEditingController();
  final profileDataController = ProfileDataController();
  final CloudinaryImageService _cloudinaryService = CloudinaryImageService(
    'div0origu',
    'trades',
  );


  TradeItemModel? selectedItem;
  final List<File> selectedImages = [];

  String? imageError;
  String? descriptionError;
  String? itemError;

  ParticipationSuggestionController({
    required this.items,
    this.isSuggestionMode = false,
  }) {
    if (items.isNotEmpty && !isSuggestionMode) {
      selectedItem = items[0];
    }
  }

  void dispose() {
    descriptionController.dispose();
    itemTitleController.dispose();
  }

  Future<void> pickImages(ImagePicker picker) async {
    try {
      final List<XFile> pickedFiles = await picker.pickMultiImage(
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );

      if (pickedFiles.isNotEmpty) {
        final newImages = pickedFiles.map((file) => File(file.path)).toList();
        newImages.removeWhere((newFile) =>
            selectedImages.any((existing) => existing.path == newFile.path));
        selectedImages.addAll(newImages);
        imageError = null;
      }
    } catch (e) {
      imageError = "Failed to pick images: ${e.toString()}";
    }
  }

  bool validate() {
    bool isValid = true;
    if (isSuggestionMode || selectedItem == null) {
      if (itemTitleController.text.trim().isEmpty) {
        itemError = "Please enter an item title";
        isValid = false;
      } else {
        itemError = null;
      }
    }

    if (selectedImages.isEmpty) {
      imageError = "Please add at least one image";
      isValid = false;
    } else {
      imageError = null;
    }

    if (descriptionController.text.trim().isEmpty) {
      descriptionError = "Please add a description";
      isValid = false;
    } else {
      descriptionError = null;
    }

    return isValid;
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

  Future<TradeItemModel> createItem() async {
    _uploadImages(selectedImages);

    if (!validate()) {
      throw Exception("Cannot create item - form is not valid");
    }

    return TradeItemModel(
      uid:profileDataController.currentUserId,
      name: isSuggestionMode ? itemTitleController.text : selectedItem!.name,
      description: descriptionController.text,
      images:await _uploadImages(selectedImages),
    );
  }

}