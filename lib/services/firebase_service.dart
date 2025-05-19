import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseTradeService implements TradeRepository {
  final FirebaseFirestore _firestore;

  FirebaseTradeService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<String> createTrade(TradeCardModel trade) async {
    try {
      final docRef = await _firestore.collection('trades').add(trade.toJson());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create trade: $e');
    }
  }

  @override
  Future<List<TradeCardModel>> getAllTrades() async {
    try {
      final querySnapshot = await _firestore
          .collection('trades')
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch trades: $e');
    }
  }

  @override
  Future<void> deleteTrade(String tradeId) async {
    try {
      await _firestore.collection('trades').doc(tradeId).delete();
    } catch (e) {
      throw Exception('Failed to delete trade: $e');
    }
  }

  @override
  Future<List<TradeCardModel>> getUserTrades(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('trades')
          .where('uid', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch user trades: $e');
    }
  }

  @override
  Future<List<TradeCardModel>> getTradesByCategory(String categoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('trades')
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch category trades: $e');
    }
  }

  @override
  Future<void> updateTrade({
    required String tradeId,
    required TradeCardModel updatedTrade,
  }) async {
    try {
      await _firestore
          .collection('trades')
          .doc(tradeId)
          .update(updatedTrade.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Firestore error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update trade: $e');
    }
  }
}