import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String? id;
  final String userId;
  final String bookerName;
  final String email;
  final String phoneNumber;
  final String address;
  final DateTime dateTime;
  final String timeSlot; // e.g., "09:00 - 12:00"
  final String cleanerGenderPreference; // "No Preference", "Female", "Male"
  final double totalPrice;
  final String? paymentReceiptUrl;
  final String? paymentReceiptBase64; // Store receipt as base64 instead of URL
  final String status; // "pending", "confirmed", "completed", "cancelled"
  final String? assignedCleanerName;
  final String? assignedCleanerImageUrl;
  final DateTime createdAt;

  BookingModel({
    this.id,
    required this.userId,
    required this.bookerName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.dateTime,
    required this.timeSlot,
    required this.cleanerGenderPreference,
    required this.totalPrice,
    this.paymentReceiptUrl,
    this.paymentReceiptBase64,
    this.status = 'pending',
    this.assignedCleanerName,
    this.assignedCleanerImageUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bookerName': bookerName,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'dateTime': Timestamp.fromDate(dateTime),
      'timeSlot': timeSlot,
      'cleanerGenderPreference': cleanerGenderPreference,
      'totalPrice': totalPrice,
      'paymentReceiptUrl': paymentReceiptUrl,
      'paymentReceiptBase64': paymentReceiptBase64,
      'status': status,
      'assignedCleanerName': assignedCleanerName,
      'assignedCleanerImageUrl': assignedCleanerImageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore document
  factory BookingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BookingModel(
      id: documentId,
      userId: map['userId'] ?? '',
      bookerName: map['bookerName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      timeSlot: map['timeSlot'] ?? '',
      cleanerGenderPreference: map['cleanerGenderPreference'] ?? 'No Preference',
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      paymentReceiptUrl: map['paymentReceiptUrl'],
      paymentReceiptBase64: map['paymentReceiptBase64'],
      status: map['status'] ?? 'pending',
      assignedCleanerName: map['assignedCleanerName'],
      assignedCleanerImageUrl: map['assignedCleanerImageUrl'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Create a copy with updated fields
  BookingModel copyWith({
    String? id,
    String? userId,
    String? bookerName,
    String? email,
    String? phoneNumber,
    String? address,
    DateTime? dateTime,
    String? timeSlot,
    String? cleanerGenderPreference,
    double? totalPrice,
    String? paymentReceiptUrl,
    String? paymentReceiptBase64,
    String? status,
    String? assignedCleanerName,
    String? assignedCleanerImageUrl,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookerName: bookerName ?? this.bookerName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      dateTime: dateTime ?? this.dateTime,
      timeSlot: timeSlot ?? this.timeSlot,
      cleanerGenderPreference: cleanerGenderPreference ?? this.cleanerGenderPreference,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentReceiptUrl: paymentReceiptUrl ?? this.paymentReceiptUrl,
      paymentReceiptBase64: paymentReceiptBase64 ?? this.paymentReceiptBase64,
      status: status ?? this.status,
      assignedCleanerName: assignedCleanerName ?? this.assignedCleanerName,
      assignedCleanerImageUrl: assignedCleanerImageUrl ?? this.assignedCleanerImageUrl,
      createdAt: this.createdAt,
    );
  }
}
