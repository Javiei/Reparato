import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection reference
  CollectionReference get _bookingsCollection =>
      _firestore.collection('bookings');

  // Stream of bookings for a specific customer
  Stream<List<Booking>> getCustomerBookings(String customerId) {
    return _bookingsCollection
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Booking.fromFirestore(doc))
              .toList();
        });
  }

  // Stream of bookings for a specific provider
  Stream<List<Booking>> getProviderBookings(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Booking.fromFirestore(doc))
              .toList();
        });
  }

  // Create a new booking
  Future<void> createBooking(Booking booking) async {
    await _bookingsCollection.doc(booking.id).set(booking.toFirestore());
  }

  // Update booking status
  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus status,
  ) async {
    final Map<String, dynamic> updates = {
      'status': status.toString().split('.').last,
      'updatedAt': Timestamp.now(),
    };

    if (status == BookingStatus.completed) {
      updates['completedAt'] = Timestamp.now();
    }

    await _bookingsCollection.doc(bookingId).update(updates);
  }

  // Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    final doc = await _bookingsCollection.doc(bookingId).get();
    if (doc.exists) {
      return Booking.fromFirestore(doc);
    }
    return null;
  }

  Future<void> deleteBooking(String bookingId) async {
    await _bookingsCollection.doc(bookingId).delete();
  }

  Future<String?> uploadBeforePhoto(String bookingId, File file) async {
    try {
      final ref = _storage.ref().child('bookings/$bookingId/before_photo.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error uploading before photo: $e');
      return null;
    }
  }
}
