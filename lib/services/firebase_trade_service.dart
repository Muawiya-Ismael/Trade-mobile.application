import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cloudinary_image_service.dart';

class FirebaseTradeService implements TradeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var lastDoc = null;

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
          .where('status', isEqualTo: 'pending')
          .orderBy('date', descending: true)
          .limit(3)
          .get();

      lastDoc = querySnapshot.docs.last;

      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();


    } catch (e) {
      if (e is FirebaseException && e.code == 'invalid-argument') {
        print('Invalid document snapshot: $e');
        return [];
      }
      print('Failed to fetch category trades: $e');
      return [];
    }
  }

  // @override
  // Future<List<TradeCardModel>> getMoreTradesByCategory(String categoryId) async {
  //   try {
  //
  //     final querySnapshot = await _firestore
  //         .collection('trades')
  //         .where('categoryId', isEqualTo: categoryId)
  //         .where('status', isEqualTo: 'pending')
  //         .orderBy('date', descending: true)
  //         .limit(3)
  //         .startAfterDocument(lastDoc)
  //         .get();
  //
  //     lastDoc = querySnapshot.docs.last;
  //
  //     return querySnapshot.docs.map((doc) {
  //       return TradeCardModel.fromJson({
  //         ...doc.data(),
  //         'id': doc.id,
  //       });
  //     }).toList();
  //
  //
  //   } catch (e) {
  //     throw Exception('Failed to fetch category trades: $e');
  //   }
  // }

  @override
  Future<List<TradeCardModel>> getMoreTradesByCategory(String categoryId) async {
    try {
      final query = _firestore
          .collection('trades')
          .where('categoryId', isEqualTo: categoryId)
          .where('status', isEqualTo: 'pending')
          .orderBy('date', descending: true)
          .limit(3);

      final querySnapshot = lastDoc != null
          ? await query.startAfterDocument(lastDoc!).get()
          : await query.get();

      if (querySnapshot.docs.isEmpty) {
        return [];
      }
      lastDoc = querySnapshot.docs.last;
      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();

    } catch (e) {
      if (e is FirebaseException && e.code == 'invalid-argument') {
        print('Invalid document snapshot: $e');
        return [];
      }
      print('Failed to fetch category trades: $e');
      return [];
    }
  }

  @override
  Future<bool> finishTrade(String tradeId) {
    try {
      final tradeDoc = _firestore.collection('trades').doc(tradeId);
      return tradeDoc.update({'status': 'success'}).then((_) => true);
    } catch (e) {
      throw Exception('Failed to finish trade: $e');
    }
  }

  @override
  Future<List<TradeCardModel>> getTradesByStatus(TradeStatus status) async{
    try {
      final querySnapshot = await _firestore
          .collection('trades')
          .where('status', isEqualTo: 'pending')
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch this $status trades: $e');
    }
  }

  
}