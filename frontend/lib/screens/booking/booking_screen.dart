import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/booking_model.dart';
import '../../services/auth_service.dart';
import '../payment/payment_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({Key? key}) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  
  // Form values
  DateTime? _selectedDate;
  String _selectedTimeSlot = '09:00 - 12:00';
  String _cleanerPreference = 'Female';
  final double _totalPrice = 500.0;
  
  final List<String> _timeSlots = [
    '09:00 - 12:00',
    '13:00 - 16:00',
    '16:00 - 19:00',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userData = await _authService.getUserData(user.uid);
      if (userData != null && mounted) {
        setState(() {
          _emailController.text = userData.email;
          _phoneController.text = userData.phoneNumber ?? '';
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryBrown,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _proceedToPayment() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date')),
        );
        return;
      }

      final user = _authService.currentUser;
      if (user == null) return;

      final booking = BookingModel(
        userId: user.uid,
        bookerName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        dateTime: _selectedDate!,
        timeSlot: _selectedTimeSlot,
        cleanerGenderPreference: _cleanerPreference,
        totalPrice: _totalPrice,
      );

      // Navigate to payment screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentScreen(booking: booking),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Book Cleaning Service',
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Schedule Section
                _buildSectionTitle('Schedule'),
                const SizedBox(height: 15),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _selectDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Date',
                                labelStyle: GoogleFonts.poppins(
                                  color: AppTheme.textLight,
                                  fontSize: 12,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              child: Text(
                                _selectedDate == null
                                    ? 'Select date'
                                    : DateFormat('dd MMM yyyy').format(_selectedDate!),
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: _selectedDate == null
                                      ? AppTheme.textLight
                                      : AppTheme.textDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedTimeSlot,
                            decoration: InputDecoration(
                              labelText: 'Time',
                              labelStyle: GoogleFonts.poppins(
                                color: AppTheme.textLight,
                                fontSize: 12,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            isExpanded: true, // FIX 1: Prevents overflow in dropdown
                            items: _timeSlots.map((slot) {
                              return DropdownMenuItem(
                                value: slot,
                                child: Text(
                                  slot,
                                  style: GoogleFonts.poppins(fontSize: 13), // Slightly smaller font
                                  overflow: TextOverflow.ellipsis, // Prevents text overflow
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedTimeSlot = value!);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Your Details Section
                _buildSectionTitle('Your Details'),
                const SizedBox(height: 15),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Booker Name',
                            hintText: 'Enter Full Name',
                            prefixIcon: Icon(Icons.person_outline, color: AppTheme.textLight),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            hintText: 'name@gmail.com',
                            prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textLight),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone Number',
                            hintText: '+66_ _ _ _ _ _ _ _ _',
                            prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.textLight),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your phone number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Dormitory/Residence',
                            hintText: 'Enter address near MFU',
                            prefixIcon: Icon(Icons.location_on_outlined, color: AppTheme.textLight),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your address';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Cleaner Gender Preference
                _buildSectionTitle('Cleaner Gender Preference'),
                const SizedBox(height: 15),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        _buildPreferenceChip('No Preference'),
                        const SizedBox(width: 10),
                        _buildPreferenceChip('Female'),
                        const SizedBox(width: 10),
                        _buildPreferenceChip('Male'),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Total Price and Button
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column( // FIX 2: Changed from Row to Column for better responsiveness
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Price',
                                  style: GoogleFonts.poppins(
                                    color: AppTheme.textLight,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${_totalPrice.toInt()} Baht',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _proceedToPayment,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                            ),
                            child: Text('Proceed to Payment'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppTheme.darkBrown,
      ),
    );
  }

  Widget _buildPreferenceChip(String label) {
    final isSelected = _cleanerPreference == label;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _cleanerPreference = label);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.lightBrown : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isSelected ? AppTheme.primaryBrown : AppTheme.textLight,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppTheme.darkBrown : AppTheme.textLight,
            ),
          ),
        ),
      ),
    );
  }
}
