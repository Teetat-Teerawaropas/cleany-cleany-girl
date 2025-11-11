import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'dart:convert';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new booking
  Future<String> createBooking(BookingModel booking) async {
    try {
      DocumentReference docRef = await _firestore.collection('bookings').add(booking.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create booking: ${e.toString()}');
    }
  }

  // Get user's bookings
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get bookings: ${e.toString()}');
    }
  }

  // Get single booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('bookings').doc(bookingId).get();
      
      if (doc.exists) {
        return BookingModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get booking: ${e.toString()}');
    }
  }

  // Update booking
  Future<void> updateBooking(String bookingId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update(data);
    } catch (e) {
      throw Exception('Failed to update booking: ${e.toString()}');
    }
  }

  // Upload payment receipt (stores as base64 in Firestore instead of Storage)
  Future<String> uploadPaymentReceipt(String bookingId, File imageFile) async {
    try {
      // Read image file as bytes
      List<int> imageBytes = await imageFile.readAsBytes();
      
      // Convert to base64 string
      String base64Image = base64Encode(imageBytes);
      
      // Store base64 string in Firestore
      await updateBooking(bookingId, {
        'paymentReceiptBase64': base64Image,
        'status': 'confirmed',
      });
      
      return 'Receipt uploaded successfully';
    } catch (e) {
      throw Exception('Failed to upload receipt: ${e.toString()}');
    }
  }

  // Assign cleaner to booking (for admin)
  Future<void> assignCleaner(
    String bookingId,
    String cleanerName,
    String cleanerImageUrl,
  ) async {
    try {
      await updateBooking(bookingId, {
        'assignedCleanerName': cleanerName,
        'assignedCleanerImageUrl': cleanerImageUrl,
        'status': 'confirmed',
      });
    } catch (e) {
      throw Exception('Failed to assign cleaner: ${e.toString()}');
    }
  }

  // Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      await updateBooking(bookingId, {'status': 'cancelled'});
    } catch (e) {
      throw Exception('Failed to cancel booking: ${e.toString()}');
    }
  }

  // Complete booking
  Future<void> completeBooking(String bookingId) async {
    try {
      await updateBooking(bookingId, {'status': 'completed'});
    } catch (e) {
      throw Exception('Failed to complete booking: ${e.toString()}');
    }
  }

  // Stream of user's bookings
  Stream<List<BookingModel>> getUserBookingsStream(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(
                  doc.data(),
                  doc.id,
                ))
            .toList());
  }
}
