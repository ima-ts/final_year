
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BookAppointmentPage extends StatefulWidget {
  final String specialistId;

  const BookAppointmentPage({
    super.key,
    required this.specialistId,
  });

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  TextEditingController descriptionController = TextEditingController();
  bool isLoading = false;
  bool isFetchingSchedules = true;
  List schedules = [];
  String? selectedScheduleId;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> fetchSchedules() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');

      if (urls == null || urls.isEmpty) {
        Fluttertoast.showToast(
          msg: "Server URL not found!",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        setState(() {
          isFetchingSchedules = false;
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$urls/user_view_consultation_schedule/'),
        body: {'specialist_id': widget.specialistId},
      );

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        setState(() {
          schedules = jsondata['data'];
          isFetchingSchedules = false;
        });
      } else {
        setState(() {
          isFetchingSchedules = false;
        });
        Fluttertoast.showToast(
          msg: "No consultation schedule found",
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      setState(() {
        isFetchingSchedules = false;
      });
      Fluttertoast.showToast(
        msg: "Error fetching schedules: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> bookAppointment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedScheduleId == null) {
      Fluttertoast.showToast(
        msg: "Please select a time slot!",
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? urls = sh.getString('url');
    String? userId = sh.getString('lid');

    if (urls == null || urls.isEmpty) {
      Fluttertoast.showToast(
        msg: "Server URL not found!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      setState(() => isLoading = false);
      return;
    }

    if (userId == null || userId.isEmpty) {
      Fluttertoast.showToast(
        msg: "User not logged in!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      setState(() => isLoading = false);
      return;
    }

    String url = '$urls/user_book_appointment/';

    try {
      var response = await http.post(
        Uri.parse(url),
        body: {
          'user_id': userId,
          'specialist_id': widget.specialistId,
          'schedule_id': selectedScheduleId!,
          'description': descriptionController.text.trim(),
        },
      );

      var data = json.decode(response.body);

      if (data['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: data['message'] ?? "Appointment booked successfully!",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? "Booking failed",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Book Appointment",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: isFetchingSchedules
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color.fromARGB(255, 18, 82, 98),
            ),
            SizedBox(height: 16),
            Text(
              'Loading schedules...',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color.fromARGB(255, 18, 82, 98),
                        Color.fromARGB(255, 25, 110, 130),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Schedule Your Visit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Choose a convenient time slot',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 25),

                // Schedule Selection Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: Color.fromARGB(255, 18, 82, 98),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Select Time Slot',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 18, 82, 98),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      schedules.isEmpty
                          ? Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange[200]!,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Colors.orange[700],
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No schedules available for this specialist',
                                style: TextStyle(
                                  color: Colors.orange[900],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          : DropdownButtonFormField<String>(
                        value: selectedScheduleId,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.calendar_today_rounded,
                            color: Color.fromARGB(255, 18, 82, 98),
                          ),
                          hintText: "Choose a time slot",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color:
                              Color.fromARGB(255, 18, 82, 98),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        items: schedules
                            .map<DropdownMenuItem<String>>((s) {
                          return DropdownMenuItem<String>(
                            value: s['id'].toString(),
                            child: Text(
                              "${s['day']} — ${s['start_time']} to ${s['end_time']}",
                              style: TextStyle(fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedScheduleId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a time slot';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Description Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            color: Color.fromARGB(255, 18, 82, 98),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Reason for Visit',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 18, 82, 98),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText:
                          "Describe your symptoms or reason for consultation...",
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 18, 82, 98),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: EdgeInsets.all(16),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please describe your reason for visit';
                          }
                          if (value.trim().length < 10) {
                            return 'Please provide more details (min 10 characters)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Book Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : bookAppointment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 18, 82, 98),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: isLoading
                        ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Confirm Booking",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Info Card
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Colors.blue[700],
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'You will receive a confirmation once your appointment is approved by the specialist.',
                          style: TextStyle(
                            color: Colors.blue[900],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}