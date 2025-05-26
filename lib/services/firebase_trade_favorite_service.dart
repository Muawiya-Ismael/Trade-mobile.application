import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../controllers/profile_data_controller.dart';
import '../models/trade_card_model.dart';
import '../repositories/trade_favorite_repository.dart';

class FirebaseTradeFavoriteService implements TradeFavoriteRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final profileDataController = ProfileDataController();


  @override
  Future<bool> addToFavorites(String tradeId) async {
    final userId = profileDataController.currentUserId;
    try {
      final batch = _firestore.batch();

      final userFavoritesDocRef = _firestore
          .collection('userFavorites')
          .doc(userId);

      batch.set(userFavoritesDocRef, {
        'favoriteTrades': FieldValue.arrayUnion([tradeId]),

      }, SetOptions(merge: true));

      await batch.commit();
      return true;
    } catch (e) {
      debugPrint('Failed to add to favorites: $e');
      throw Exception('Failed to add to favorites: $e');
    }
  }



  @override
  Future<List<String>> getFavoriteTrades() async {
    try {
      final userId = profileDataController.currentUserId;

      final userFavoritesDoc = await _firestore
          .collection('userFavorites')
          .doc(userId)
          .get();

      if (!userFavoritesDoc.exists) {
        return [];
      }

      return List<String>.from(userFavoritesDoc.data()?['favoriteTrades'] ?? []);
    } catch (e) {
      debugPrint('Failed to get favorite trades: $e');
      return [];
    }
  }

  @override
  Future<bool> isFavorite(String tradeId) async {
    try {
      final userId = profileDataController.currentUserId;

      final userFavoritesDoc = await _firestore
          .collection('userFavorites')
          .doc(userId)
          .get();

      if (!userFavoritesDoc.exists) {
        return false;
      }
      final favoriteTrades = List<String>.from(
          userFavoritesDoc.data()?['favoriteTrades'] ?? []
      );
      return favoriteTrades.contains(tradeId);
    } catch (e) {
      debugPrint('Failed to check favorite status: $e');
      throw Exception('Failed to check favorite status: $e');
    }
  }

  @override
  Future<bool> removeFromFavorites(String tradeId) async {
    final userId = profileDataController.currentUserId;
    try {
      final userFavoritesDocRef = _firestore
          .collection('userFavorites')
          .doc(userId);

      final doc = await userFavoritesDocRef.get();
      if (!doc.exists) {
        return false;
      }

      await userFavoritesDocRef.update({
        'favoriteTrades':  FieldValue.arrayRemove([tradeId]),

      });

      return true;
    } catch (e) {
      debugPrint('Failed to remove from favorites: $e');
      throw Exception('Failed to remove from favorites: $e');
    }
  }
  @override
  Stream<List<String>> favoritesStream() {
    final userId = profileDataController.currentUserId;

    return _firestore
        .collection('userFavorites')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return [];
      }
      return List<String>.from(snapshot.data()?['favoriteTrades'] ?? []);
    });
  }


  @override
  Future<List<TradeCardModel>> getTradesByIds(List<String> tradeIds) async {
    if (tradeIds.isEmpty) return [];

    try {
      final query = await _firestore
          .collection('trades')
          .where(FieldPath.documentId, whereIn: tradeIds)
          .get();

      return query.docs.map((doc) {
        return TradeCardModel.fromJson(doc.data()..['id'] = doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Failed to fetch favorited trades: $e');
      throw Exception('Failed to load favorites: $e');
    }
  }
}