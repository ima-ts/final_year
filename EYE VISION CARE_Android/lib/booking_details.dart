

import 'dart:convert';
import 'package:eye_vision_care/prescription.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'booking_payment.dart';
import 'chatscreen.dart';
import 'diet_plans.dart';

class ViewBookingsPage extends StatefulWidget {
  const ViewBookingsPage({super.key});

  @override
  State<ViewBookingsPage> createState() => _ViewBookingsPageState();
}

class _ViewBookingsPageState extends State<ViewBookingsPage> {
  List bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    setState(() {
      isLoading = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');
      String? lid = sh.getString('lid');

      if (urls == null || urls.isEmpty || lid == null || lid.isEmpty) {
        Fluttertoast.showToast(msg: "Server URL or user ID not found!");
        setState(() {
          isLoading = false;
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$urls/user_view_booking_details/'),
        body: {'lid': lid},
      );

      var data = json.decode(response.body);

      if (data['status'] == 'ok') {
        setState(() {
          bookings = data['data'];
        });
      } else {
        Fluttertoast.showToast(msg: data['message'] ?? "No bookings found");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching bookings: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'booking_confirmed':
        return Color(0xFF66BB6A);
      case 'pending':
        return Color(0xFFFFA726);
      case 'paid':
        return Color(0xFF42A5F5);
      case 'cancelled':
        return Color(0xFFEF5350);
      default:
        return Colors.grey;
    }
  }

  Widget buildBookingCard(Map booking) {
    bool isPending = booking['booking_status'] == 'booking_confirmed' &&
        booking['payment_status'] == 'pending';
    bool isPaid = booking['booking_status'] == 'booking_confirmed' &&
        booking['payment_status'] == 'paid';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 18, 82, 98),
              Color.fromARGB(255, 25, 110, 130),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row with Icon and Description
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.calendar_today_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      booking['description'] ?? "Appointment",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Specialist Info Card
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(
                      Icons.person_rounded,
                      "Specialist",
                      booking['specialist_name'] ?? 'N/A',
                    ),
                    SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.calendar_month_rounded,
                      "Day",
                      booking['day'] ?? 'N/A',
                    ),
                    SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.access_time_rounded,
                      "Time",
                      "${booking['start_time'] ?? '--'} - ${booking['end_time'] ?? '--'}",
                    ),
                    SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.currency_rupee_rounded,
                      "Consultation Fee",
                      "₹${booking['consultation_fee'] ?? 'N/A'}",
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12),

              // Status Badges
              Row(
                children: [
                  _buildStatusBadge(
                    "Booking",
                    booking['booking_status'] ?? 'N/A',
                    _getStatusColor(booking['booking_status'] ?? ''),
                  ),
                  SizedBox(width: 8),
                  _buildStatusBadge(
                    "Payment",
                    booking['payment_status'] ?? 'N/A',
                    _getStatusColor(booking['payment_status'] ?? ''),
                  ),
                ],
              ),

              SizedBox(height: 8),

              // Created Date
              Text(
                "Booked on: ${booking['created_at'] ?? 'N/A'}",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),

              SizedBox(height: 16),

              // Action Buttons
              if (isPending) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookingPaymentPage(
                            bookingId: booking['id'].toString(),
                            amount: booking['consultation_fee'].toString(),
                          ),
                        ),
                      );
                    },
                    icon: Icon(Icons.payment_rounded),
                    label: Text("Pay Now"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF66BB6A),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ] else if (isPaid) ...[
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        context,
                        icon: Icons.chat_bubble_rounded,
                        label: "Chat",
                        color: Color(0xFF42A5F5),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyChatPage(
                                specialistId: booking['specialist_id'].toString(),
                                title: '',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _buildActionButton(
                        context,
                        icon: Icons.medical_services_rounded,
                        label: "Rx",
                        color: Color(0xFF66BB6A),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PrescriptionPage(
                                bookingId: booking['id'].toString(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _buildActionButton(
                        context,
                        icon: Icons.restaurant_menu_rounded,
                        label: "Diet",
                        color: Color(0xFFFF8A65),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DietPlanPage(
                                bookingId: booking['id'].toString(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Waiting for Approval",
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        SizedBox(width: 8),
        Text(
          "$label: ",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String label, String status, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
            SizedBox(height: 2),
            Text(
              status.replaceAll('_', ' ').toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onPressed,
      }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),
      child: Column(
        children: [
          Icon(icon, size: 22),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Appointments",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(
          color: Color.fromARGB(255, 18, 82, 98),
        ),
      )
          : bookings.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            SizedBox(height: 16),
            Text(
              "No Bookings Found",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Your appointment history will appear here",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        color: Color.fromARGB(255, 18, 82, 98),
        onRefresh: fetchBookings,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 12),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            return buildBookingCard(bookings[index]);
          },
        ),
      ),
    );
  }
}
