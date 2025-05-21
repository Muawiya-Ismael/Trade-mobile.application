import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/profile_data_controller.dart';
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
      throw Exception('Failed to add to favorites: $e');
    }
  }

  @override
  Future<List<String>> getFavoriteTrades() {
    // TODO: implement getFavoriteTrades
    throw UnimplementedError();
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
      final participatedTrades = List<String>.from(
          userFavoritesDoc.data()?['favoriteTrades'] ?? []
      );
      return participatedTrades.contains(tradeId);
    } catch (e) {
      throw Exception('Failed to check favorite status: $e');
    }
  }

  @override
  Future<bool> removeFromFavorites(String tradeId) async {
    final userId = profileDataController.currentUserId;
    try {
      final batch = _firestore.batch();

      final userFavoritesDocRef = _firestore
          .collection('userFavorites')
          .doc(userId);

      batch.update(userFavoritesDocRef, {
        'favoriteTrades':  FieldValue.arrayRemove([tradeId]),
      });

      await batch.commit();
      return true;

    } catch (e) {
      throw Exception('Failed to add to favorites: $e');
    }
  }

}