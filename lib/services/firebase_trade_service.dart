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
      // Query without orderBy to avoid composite index requirement
      final querySnapshot = await _firestore
          .collection('trades')
          .where('uid', isEqualTo: userId)
          .get();

      final trades = querySnapshot.docs.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();

      // Sort in memory instead of using Firestore orderBy
      trades.sort((a, b) => b.date.compareTo(a.date));

      return trades;
    } catch (e) {
      throw Exception('Failed to fetch user trades: $e');
    }
  }

  // New method to get trades that a user has participated in
  Future<List<TradeCardModel>> getParticipatedTrades(String userId) async {
    try {
      // First get the user's participation document
      final userParticipationDoc = await _firestore
          .collection('userParticipations')
          .doc(userId)
          .get();

      if (!userParticipationDoc.exists) {
        return [];
      }

      final participatedTradeIds = List<String>.from(
          userParticipationDoc.data()?['participatedTrades'] ?? []
      );

      if (participatedTradeIds.isEmpty) {
        return [];
      }

      // Get the actual trade documents in batches (Firestore 'in' queries are limited to 10 items)
      final List<TradeCardModel> participatedTrades = [];

      // Process in batches of 10
      for (int i = 0; i < participatedTradeIds.length; i += 10) {
        final batchIds = participatedTradeIds.skip(i).take(10).toList();

        // Remove orderBy to avoid composite index issues
        final querySnapshot = await _firestore
            .collection('trades')
            .where(FieldPath.documentId, whereIn: batchIds)
            .get();

        final batchTrades = querySnapshot.docs.map((doc) {
          return TradeCardModel.fromJson({
            ...doc.data(),
            'id': doc.id,
          });
        }).toList();

        participatedTrades.addAll(batchTrades);
      }

      // Sort by date in memory since we removed Firestore orderBy
      participatedTrades.sort((a, b) => b.date.compareTo(a.date));

      return participatedTrades;
    } catch (e) {
      throw Exception('Failed to fetch participated trades: $e');
    }
  }

  // New method to get all trades related to a user (created + participated)
  Future<List<TradeCardModel>> getAllUserRelatedTrades(String userId) async {
    try {
      final userCreatedTrades = await getUserTrades(userId);
      final participatedTrades = await getParticipatedTrades(userId);

      // Combine and remove duplicates using a Map
      final allTradesMap = <String, TradeCardModel>{};

      // Add user created trades
      for (final trade in userCreatedTrades) {
        allTradesMap[trade.id] = trade;
      }

      // Add participated trades
      for (final trade in participatedTrades) {
        allTradesMap[trade.id] = trade;
      }

      final allTrades = allTradesMap.values.toList();

      // Sort by date (newest first)
      allTrades.sort((a, b) => b.date.compareTo(a.date));

      return allTrades;
    } catch (e) {
      throw Exception('Failed to fetch all user related trades: $e');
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

  @override
  Future<List<TradeCardModel>> getTradesByCategoryAndName(String categoryId, String name) async {
    try {
      final querySnapshot = await _firestore
          .collection('trades')
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('date', descending: true)
          .get();

      final filtered = querySnapshot.docs.where((doc) {
        final itemName = doc['tradeItems']['mainItem']['name'].toString().toLowerCase();
        return itemName.contains(name.toLowerCase());
      }).toList();

      return filtered.map((doc) {
        return TradeCardModel.fromJson({
          ...doc.data() as Map<String, dynamic>,
          'id': doc.id,
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch category trades: $e');
    }
  }

}