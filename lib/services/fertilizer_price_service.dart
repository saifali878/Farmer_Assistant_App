import 'package:cloud_firestore/cloud_firestore.dart';

class FertilizerPriceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchPrices() {
    return _firestore.collection('market_prices').snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchPrice(
    String fertilizerId,
  ) {
    return _firestore
        .collection('market_prices')
        .doc(fertilizerId.toLowerCase())
        .snapshots();
  }
}
