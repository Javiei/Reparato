import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get messages for a specific booking (organized by bookingId)
  Stream<List<Message>> getMessages(String bookingId) {
    return _firestore
        .collection('bookings')
        .doc(bookingId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Message.fromFirestore(doc))
              .toList();
        });
  }

  // Send a message
  Future<void> sendMessage(Message message) async {
    await _firestore
        .collection('bookings')
        .doc(message.bookingId)
        .collection('messages')
        .add(message.toFirestore());

    // Update booking's chatStarted flag if needed
    await _firestore.collection('bookings').doc(message.bookingId).update({
      'chatStarted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
