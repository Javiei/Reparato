import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class ProviderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Stream of the current provider's data
  Stream<AppUser?> getProviderStream(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return AppUser.fromFirestore(snapshot);
      }
      return null;
    });
  }

  // Update provider availability
  Future<void> updateAvailability(String uid, bool isAvailable) async {
    await _usersCollection.doc(uid).update({
      'providerProfile.isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update provider services
  Future<void> updateServices(String uid, List<String> services) async {
    await _usersCollection.doc(uid).update({
      'providerProfile.services': services,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update provider profile (entire map)
  Future<void> updateProviderProfile(
    String uid,
    Map<String, dynamic> profileData,
  ) async {
    await _usersCollection.doc(uid).update({
      'providerProfile': profileData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update bio only
  Future<void> updateBio(String uid, String bio) async {
    await _usersCollection.doc(uid).update({
      'providerProfile.bio': bio,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update gallery only
  Future<void> updateGallery(String uid, List<String> gallery) async {
    await _usersCollection.doc(uid).update({
      'providerProfile.gallery': gallery,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update service prices only
  Future<void> updateServicePrices(
    String uid,
    Map<String, double> servicePrices,
  ) async {
    await _usersCollection.doc(uid).update({
      'providerProfile.servicePrices': servicePrices,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
