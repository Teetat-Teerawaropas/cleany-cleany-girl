// =============================================================================
// Email Service - Cleany Cleany House
// =============================================================================
// Handles all email notifications for booking confirmations and cleaner
// assignments. Integrates with Google Apps Script to send emails via Gmail
// and automatically log bookings to Google Sheets.
//
// Features:
// - Send booking confirmation emails to customers
// - Send cleaner assignment notifications
// - Automatic Google Sheets integration for booking tracking
// - Professional email templates with brand styling
//
// Setup: Update _scriptUrl with your deployed Google Apps Script Web App URL
// =============================================================================

import 'package:http/http.dart' as http;
import 'dart:convert';

class EmailService {
  // Replace this with your Google Apps Script Web App URL
  static const String _scriptUrl = 'https://script.google.com/macros/s/AKfycbw9Krwiww6Wiwy4Ms-VRQMOFqJv255uf0f8gDbxlypxqZfgKyaE1as98MBeyPioXrA4/exec';

  // ===========================================================================
  // Send Booking Confirmation Email
  // ===========================================================================
  // Sends a professional email to the customer confirming their booking
  // and automatically saves the booking details to Google Sheets.
  //
  // Parameters:
  //   - bookingId: Unique booking identifier
  //   - to: Customer email address
  //   - bookerName: Customer's full name
  //   - phoneNumber: Customer's contact number
  //   - dateTime: Booking date (formatted)
  //   - timeSlot: Selected time slot
  //   - address: Service location
  //   - cleanerPreference: Male/Female preference
  //   - totalPrice: Service price in Baht
  //   - hasReceipt: Whether payment receipt was uploaded
  //
  // Returns: true if email sent successfully, false otherwise
  // ===========================================================================
  Future<bool> sendBookingConfirmation({
    required String bookingId,
    required String to,
    required String bookerName,
    required String phoneNumber,
    required String dateTime,
    required String timeSlot,
    required String address,
    required String cleanerPreference,
    required double totalPrice,
    bool hasReceipt = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_scriptUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'sendBookingConfirmation',
          'bookingId': bookingId,
          'to': to,
          'bookerName': bookerName,
          'phoneNumber': phoneNumber,
          'dateTime': dateTime,
          'timeSlot': timeSlot,
          'address': address,
          'cleanerPreference': cleanerPreference,
          'totalPrice': totalPrice.toString(),
          'hasReceipt': hasReceipt,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }

  // ===========================================================================
  // Send Cleaner Assignment Notification
  // ===========================================================================
  // Sends an email to the customer notifying them that a cleaner has been
  // assigned to their booking. Also updates the booking status in Google Sheets.
  //
  // Parameters:
  //   - to: Customer email address
  //   - bookerName: Customer's full name
  //   - cleanerName: Assigned cleaner's name
  //   - dateTime: Booking date
  //   - timeSlot: Scheduled time slot
  //   - address: Service location
  //
  // Returns: true if email sent successfully, false otherwise
  // ===========================================================================
  Future<bool> sendCleanerAssignmentNotification({
    required String to,
    required String bookerName,
    required String cleanerName,
    required String dateTime,
    required String timeSlot,
    required String address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_scriptUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'sendCleanerAssignment',
          'to': to,
          'bookerName': bookerName,
          'cleanerName': cleanerName,
          'dateTime': dateTime,
          'timeSlot': timeSlot,
          'address': address,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }
}
