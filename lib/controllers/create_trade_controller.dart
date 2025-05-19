import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trade_app/controllers/participation_suggestion_dialog_controller.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import '../models/item_model.dart';
import '../models/trade_card_model.dart';
import '../models/trade_items_model.dart';
import 'package:intl/intl.dart';
import '../repositories/trade_repository.dart';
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

  // bool submit() {
  //   if (formKey.currentState!.validate() &&
  //       yourItemController.validate() &&
  //       preferredItemsControllers.every((c) => c.validate())) {
  //     return true;
  //   }
  //   return false;
  // }

  Future<bool> submit() async {
    if (formKey.currentState!.validate() &&
        yourItemController.validate() &&
        preferredItemsControllers.every((c) => c.validate())) {
      try {
        final trade = createTradeCard();
        await _tradeRepository.createTrade(trade);
        return true;
      } catch (e) {
        debugPrint('Error creating trade: $e');
        return false;
      }
    }
    return false;
  }

  TradeCardModel createTradeCard() {
    final yourItem = TradeItemModel(
      name:yourItemController.itemTitleController.text.trim(),
      description: yourItemController.descriptionController.text.trim(),
      images: yourItemController.selectedImages.map((file) => file.path).toList(),
    );

    final preferredItems = preferredItemsControllers.map((controller) {
      return TradeItemModel(
        name:  controller.itemTitleController.text.trim(),
        description: controller.descriptionController.text.trim(),
        images: controller.selectedImages.map((file) => file.path).toList(),
      );
    }).toList();

    return TradeCardModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      uid: profileDataController.currentUserId,
      categoryId: categoryId,
      profileImage: 'assets/images/default_user.png',
      name: profileDataController.currentUserName,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      status: TradeStatus.pending,
      mortgaged: int.tryParse(escrowAmount.text.trim()) ?? 0,
      tradeItems: TradeItemsModel(
        mainItem: yourItem,
        optionItems: preferredItems,
      ),
    );
  }
}