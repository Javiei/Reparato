import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/service_model.dart';

class ProfessionalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Stream of all professionals
  Stream<List<AppUser>> getProfessionals() {
    return _usersCollection
        .where('activeRole', isEqualTo: 'provider')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => AppUser.fromFirestore(doc))
              .toList();
        });
  }

  // Stream of professionals by service category
  Stream<List<AppUser>> getProfessionalsByCategory(ServiceType category) {
    final typeString = category.toString().split('.').last;
    return _usersCollection
        .where('activeRole', isEqualTo: 'provider')
        .where('providerProfile.services', arrayContains: typeString)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => AppUser.fromFirestore(doc))
              .toList();
        });
  }

  // Get top rated professionals
  Stream<List<AppUser>> getTopRatedProfessionals({int limit = 5}) {
    return _usersCollection
        .where('activeRole', isEqualTo: 'provider')
        .orderBy('providerProfile.rating', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => AppUser.fromFirestore(doc))
              .toList();
        });
  }
}
