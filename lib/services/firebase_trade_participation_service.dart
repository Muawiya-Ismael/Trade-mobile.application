import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trade_app/models/item_model.dart';import 'package:trade_app/repositories/trade_participation_repository.dart';
import '../controllers/profile_data_controller.dart';

class FirebaseTradeParticipationService implements TradeParticipationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final profileDataController = ProfileDataController();

  static final FirebaseTradeParticipationService _instance = FirebaseTradeParticipationService._internal();
  FirebaseTradeParticipationService._internal();
  factory FirebaseTradeParticipationService() => _instance;


  @override
  Future<bool> participateInTrade(TradeItemModel item, String tradeId) async {
    try {
      final itemData = item.toJson();
      final tradeDocRef = _firestore.collection('trades').doc(tradeId);
      final userId = profileDataController.currentUserId;


      final tradeSnapshot = await tradeDocRef.get();
      if (!tradeSnapshot.exists) {
        throw Exception('Trade with id $tradeId not found');
      }

      final batch = _firestore.batch();

      batch.update(tradeDocRef, {
        'tradeItems.participatedItems': FieldValue.arrayUnion([itemData]),
      });

      final userParticipationDocRef = _firestore
          .collection('userParticipations')
          .doc(userId);

      batch.set(userParticipationDocRef, {
        'participatedTrades': FieldValue.arrayUnion([tradeId]),
      }, SetOptions(merge: true));

      await batch.commit();

      return true;

    } catch (e) {
      throw Exception('Failed to participate in trade: $e');
    }
  }

  @override
  Future<bool> withdrawFromTrade(String tradeId) async {
    try {
      final tradeDocRef = _firestore.collection('trades').doc(tradeId);
      final userId = profileDataController.currentUserId;

      final tradeSnapshot = await tradeDocRef.get();
      if (!tradeSnapshot.exists) {
        throw Exception('Trade with id $tradeId not found');
      }

      final batch = _firestore.batch();

      final userParticipationDocRef = _firestore
          .collection('userParticipations')
          .doc(userId);

      batch.update(userParticipationDocRef, {
        'participatedTrades': FieldValue.arrayRemove([tradeId]),
      });

      await batch.commit();

      return true;
    } catch (e) {
      throw Exception('Failed to withdraw from trade: $e');
    }
  }

  @override
  Future<bool> isParticipated(String tradeId) async {
    try {
      final userId = profileDataController.currentUserId;

      final userParticipationDoc = await _firestore
          .collection('userParticipations')
          .doc(userId)
          .get();

      if (!userParticipationDoc.exists) {
        return false;
      }

      final participatedTrades = List<String>.from(
          userParticipationDoc.data()?['participatedTrades'] ?? []
      );
      return participatedTrades.contains(tradeId);
    } catch (e) {
      throw Exception('Failed to check participation status: $e');
    }
  }

}