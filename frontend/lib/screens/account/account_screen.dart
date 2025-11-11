import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/booking_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

class AccountScreen extends StatefulWidget {
  final bool showConfirmation;

  const AccountScreen({Key? key, this.showConfirmation = false})
    : super(key: key);

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _authService = AuthService();
  final _bookingService = BookingService();

  UserModel? _user;
  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        print('Loading user data for: ${currentUser.uid}');

        // Fetch user data
        final userData = await _authService.getUserData(currentUser.uid);
        print('User data loaded: ${userData?.username}');

        // Fetch bookings
        final bookings = await _bookingService.getUserBookings(currentUser.uid);
        print('Bookings loaded: ${bookings.length} bookings');

        if (mounted) {
          setState(() {
            _user = userData;
            _bookings = bookings;
            _isLoading = false;
          });
        }
      } else {
        print('No current user found');
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        setState(() => _isLoading = false);

        // Show error message to user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Confirm Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Account',
          style: GoogleFonts.poppins(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUserData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUserData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // User Profile Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Profile Image
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTheme.lightBrown,
                          backgroundImage: _user?.profileImageUrl != null
                              ? NetworkImage(_user!.profileImageUrl!)
                              : null,
                          child: _user?.profileImageUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppTheme.darkBrown,
                                )
                              : null,
                        ),

                        const SizedBox(width: 20),

                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _user?.username ?? 'User',
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _user?.email ?? '',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppTheme.textLight,
                                ),
                              ),
                              if (_user?.phoneNumber != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  _user!.phoneNumber!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppTheme.textLight,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Success Confirmation Card (shown after booking)
                if (widget.showConfirmation) ...[
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Success Icon
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            'Booking Confirmed!',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Thank you for your booking!\nWe have received your payment and will assign a cleaner shortly.',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppTheme.textLight,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            '📧 Confirmation email has been sent to your inbox.',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppTheme.textDark,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 24),

                          // Back to Home Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // Navigate back to home and clear all routes
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const HomeScreen(),
                                  ),
                                  (route) => false,
                                );
                              },
                              icon: const Icon(Icons.home),
                              label: Text('Back to Home'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],

                // Booking History Section
                if (_bookings.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Booking History',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                      Text(
                        '${_bookings.length} ${_bookings.length == 1 ? 'booking' : 'bookings'}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Booking Cards
                  ..._bookings
                      .map((booking) => _buildBookingCard(booking))
                      .toList(),

                  const SizedBox(height: 30),
                ],

                // Empty State
                if (_bookings.isEmpty && !widget.showConfirmation) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 60,
                            color: AppTheme.textLight.withOpacity(0.5),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'No bookings yet',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textLight,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Book your first cleaning service now!',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBrown,
                    ),
                    child: Text('Log out'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    final bool isPending = booking.assignedCleanerName == null;
    final Color statusColor = isPending ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge and Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPending ? Icons.schedule : Icons.check_circle,
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isPending ? 'Pending' : 'Confirmed',
                        style: GoogleFonts.poppins(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(booking.dateTime),
                  style: GoogleFonts.poppins(
                    color: AppTheme.textLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Time Slot
            Row(
              children: [
                Icon(Icons.access_time, size: 18, color: AppTheme.darkBrown),
                const SizedBox(width: 8),
                Text(
                  booking.timeSlot,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on, size: 18, color: AppTheme.darkBrown),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.address,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // Assigned Cleaner (if available)
            if (booking.assignedCleanerName != null) ...[
              const SizedBox(height: 12),
              Divider(color: AppTheme.textLight.withOpacity(0.2)),
              const SizedBox(height: 12),

              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.lightBrown,
                    backgroundImage: booking.assignedCleanerImageUrl != null
                        ? NetworkImage(booking.assignedCleanerImageUrl!)
                        : null,
                    child: booking.assignedCleanerImageUrl == null
                        ? Icon(
                            Icons.person,
                            size: 20,
                            color: AppTheme.darkBrown,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Cleaner',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppTheme.textLight,
                        ),
                      ),
                      Text(
                        booking.assignedCleanerName!,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],

            // Price
            const SizedBox(height: 12),
            Divider(color: AppTheme.textLight.withOpacity(0.2)),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppTheme.textLight,
                  ),
                ),
                Text(
                  '฿${booking.totalPrice.toInt()}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBrown,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
