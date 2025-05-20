import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trade_app/models/item_model.dart';import 'package:trade_app/repositories/trade_participation_repository.dart';
import '../controllers/profile_data_controller.dart';

class FirebaseTradeParticipationService implements TradeParticipationRepository {
  final FirebaseFirestore _firestore;
  final profileDataController = ProfileDataController();

  FirebaseTradeParticipationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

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
        'updatedAt': FieldValue.serverTimestamp(),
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

      batch.update(tradeDocRef, {
        'tradeItems.participatedItems.uid': FieldValue.arrayRemove([userId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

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
        throw Exception('User document not found');
      }

      final participatedTrades = List<String>.from(
          userParticipationDoc.data()?['participatedTrades'] ?? []
      );

      return participatedTrades.contains(tradeId);
    } catch (e) {
      throw Exception('Failed to check participation status: $e');
    }
  }

  /*@override
  Future<void> withdrawParticipation({
    required String userId,
    required String tradeId,
  }) async {
    final userParticipationDoc = _firestore.collection('participations').doc(userId);
    final tradeDoc = _firestore.collection('trades').doc(tradeId);

    await _firestore.runTransaction((transaction) async {
      // Update user's participation document
      transaction.update(
        userParticipationDoc,
        {
          'currentTrade': FieldValue.delete(),
          'lastUpdated': FieldValue.serverTimestamp(),
        },
      );

      // Update trade document
      transaction.update(
        tradeDoc,
        {
          'currentParticipantId': FieldValue.delete(),
        },
      );
    });
  }

  @override
  Future<List<String>> getUserParticipations(String userId) async {
    final doc = await _firestore.collection('participations').doc(userId).get();
    final data = doc.data();
    if (data == null || !data.containsKey('trades')) {
      return [];
    }
    return List<String>.from(data['trades'] as List);
  }

  @override
  Stream<String?> watchCurrentParticipation(String userId) {
    return _firestore
        .collection('participations')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.data()?['currentTrade'] as String?);
  }

  @override
  Future<bool> isUserParticipating({
    required String userId,
    required String tradeId,
  }) async {
    final doc = await _firestore.collection('participations').doc(userId).get();
    return doc.data()?['currentTrade'] == tradeId;
  }*/
}