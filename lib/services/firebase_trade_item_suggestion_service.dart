import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trade_app/models/item_model.dart';
import '../repositories/trade_suggestion_repository.dart';

class FirebaseTradeItemSuggestionService implements TradeItemSuggestionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final FirebaseTradeItemSuggestionService _instance = FirebaseTradeItemSuggestionService._internal();
  FirebaseTradeItemSuggestionService._internal();
  factory FirebaseTradeItemSuggestionService() => _instance;

  @override
  Future<bool> suggestItem(TradeItemModel item, String tradeId) async {
    try {
      final itemData = item.toJson();
      final tradeDocRef = _firestore.collection('trades').doc(tradeId);

      final tradeSnapshot = await tradeDocRef.get();
      if (!tradeSnapshot.exists) {
        throw Exception('Trade with id $tradeId not found');
      }

      final batch = _firestore.batch();
      batch.update(tradeDocRef, {
        'tradeItems.optionItems': FieldValue.arrayUnion([itemData]),
      });

      await batch.commit();

      return true;

    } catch (e) {
      throw Exception('Failed to participate in trade: $e');
    }
  }

}