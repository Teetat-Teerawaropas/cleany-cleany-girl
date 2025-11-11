import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../config/theme.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/email_service.dart';
import '../account/account_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({Key? key, required this.booking}) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _bookingService = BookingService();
  final _emailService = EmailService();
  final _imagePicker = ImagePicker();
  File? _receiptImage;
  bool _isProcessing = false;

  Future<void> _uploadReceipt() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() => _receiptImage = File(image.path));
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt uploaded. Please confirm to proceed.')),
      );
    }
  }

  Future<void> _confirmBooking() async {
    if (_receiptImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload your payment receipt')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Create booking
      String bookingId = await _bookingService.createBooking(widget.booking);
      
      // Upload receipt
      await _bookingService.uploadPaymentReceipt(bookingId, _receiptImage!);
      
      // Send confirmation email (with Google Sheets logging)
      await _emailService.sendBookingConfirmation(
        bookingId: bookingId,
        to: widget.booking.email,
        bookerName: widget.booking.bookerName,
        phoneNumber: widget.booking.phoneNumber,
        dateTime: DateFormat('dd MMM yyyy').format(widget.booking.dateTime),
        timeSlot: widget.booking.timeSlot,
        address: widget.booking.address,
        cleanerPreference: widget.booking.cleanerGenderPreference,
        totalPrice: widget.booking.totalPrice,
        hasReceipt: true,
      );

      if (mounted) {
        // Navigate to account screen showing confirmation
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const AccountScreen(showConfirmation: true),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment',
          style: GoogleFonts.poppins(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Booking Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking Summary',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildSummaryRow(
                        'Date & Time',
                        '${DateFormat('dd MMM').format(widget.booking.dateTime)}, ${widget.booking.timeSlot}',
                      ),
                      const SizedBox(height: 10),
                      _buildSummaryRow(
                        'Cleaner Preference',
                        widget.booking.cleanerGenderPreference,
                      ),
                      const SizedBox(height: 10),
                      _buildSummaryRow(
                        'Location',
                        widget.booking.address,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // QR Code Payment
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Thai QR Payment Header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF003D82),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.qr_code_scanner,
                                color: const Color(0xFF003D82),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'THAI QR PAYMENT',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // PromptPay Logo
                      Image.asset(
                        'assets/images/promptpay_logo.png',
                        height: 40,
                        errorBuilder: (context, error, stackTrace) {
                          return Text(
                            'PromptPay',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E3A8A),
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // QR Code
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.textLight.withOpacity(0.3)),
                        ),
                        child: QrImageView(
                          data: 'https://promptpay.io/0891234567/${widget.booking.totalPrice.toInt()}',
                          version: QrVersions.auto,
                          size: 250,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Price
                      Text(
                        '${widget.booking.totalPrice.toInt()} Baht',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Upload Receipt Button
              OutlinedButton.icon(
                onPressed: _uploadReceipt,
                icon: Icon(
                  _receiptImage == null ? Icons.upload_file : Icons.check_circle,
                  color: _receiptImage == null ? AppTheme.darkBrown : Colors.green,
                ),
                label: Text(
                  _receiptImage == null ? 'Upload your payment receipt' : 'Receipt uploaded',
                  style: GoogleFonts.poppins(
                    color: _receiptImage == null ? AppTheme.darkBrown : Colors.green,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: _receiptImage == null ? AppTheme.darkBrown : Colors.green,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: AppTheme.textLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: AppTheme.textLight,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _confirmBooking,
                      child: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text('Confirm'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: AppTheme.textLight,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: GoogleFonts.poppins(
              color: AppTheme.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
