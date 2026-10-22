
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:location/location.dart';
import 'package:url_launcher/url_launcher.dart';
import 'booking_specialist.dart';

class ViewEyeSpecialists extends StatefulWidget {
  const ViewEyeSpecialists({super.key});

  @override
  State<ViewEyeSpecialists> createState() => _ViewEyeSpecialistsState();
}

class _ViewEyeSpecialistsState extends State<ViewEyeSpecialists> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> qualification_ = [];
  List<String> phone_ = [];
  List<String> place_ = [];
  List<String> email_ = [];
  List<String> consultationFees_ = [];
  List<String> latitude_ = [];
  List<String> longitude_ = [];

  TextEditingController searchController = TextEditingController();
  Location location = Location();
  LocationData? currentPosition;
  bool _isLoading = true;
  bool _isFetchingNearest = false;

  @override
  void initState() {
    super.initState();
    viewEyeSpecialists();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> viewEyeSpecialists({String search = '', bool nearest = false}) async {
    if (!nearest) {
      setState(() {
        _isLoading = true;
      });
    }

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
          _isLoading = false;
          _isFetchingNearest = false;
        });
        return;
      }

      String url = '$urls/user_view_eye_specialist/';
      var body = <String, String>{};

      if (search.isNotEmpty) body['search'] = search;

      if (nearest) {
        if (currentPosition == null) await getCurrentLocation();
        if (currentPosition == null) {
          Fluttertoast.showToast(
            msg: "Unable to fetch location!",
            backgroundColor: Colors.orange,
            textColor: Colors.white,
          );
          setState(() {
            _isFetchingNearest = false;
          });
          return;
        }
        body['nearest'] = 'true';
        body['latitude'] = currentPosition!.latitude.toString();
        body['longitude'] = currentPosition!.longitude.toString();
        body['distance_km'] = '5';
      }

      var response = await http.post(Uri.parse(url), body: body);
      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        List<String> id = [];
        List<String> name = [];
        List<String> qualification = [];
        List<String> phone = [];
        List<String> place = [];
        List<String> email = [];
        List<String> consultationFees = [];
        List<String> latitude = [];
        List<String> longitude = [];

        var arr = jsondata["data"];
        for (var s in arr) {
          id.add(s['id'].toString());
          name.add(s['name'].toString());
          qualification.add(s['qualification'].toString());
          phone.add(s['phone'].toString());
          place.add(s['place'].toString());
          email.add(s['email'].toString());
          consultationFees.add(s['consultation_fees'].toString());
          latitude.add(s['latitude']?.toString() ?? '');
          longitude.add(s['longitude']?.toString() ?? '');
        }

        setState(() {
          id_ = id;
          name_ = name;
          qualification_ = qualification;
          phone_ = phone;
          place_ = place;
          email_ = email;
          consultationFees_ = consultationFees;
          latitude_ = latitude;
          longitude_ = longitude;
          _isLoading = false;
          _isFetchingNearest = false;
        });
      } else {
        Fluttertoast.showToast(
          msg: "No specialists found",
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
        setState(() {
          id_.clear();
          name_.clear();
          qualification_.clear();
          phone_.clear();
          place_.clear();
          email_.clear();
          consultationFees_.clear();
          latitude_.clear();
          longitude_.clear();
          _isLoading = false;
          _isFetchingNearest = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Network error: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      setState(() {
        _isLoading = false;
        _isFetchingNearest = false;
      });
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      LocationData loc = await location.getLocation();
      setState(() {
        currentPosition = loc;
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to get location: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> openMap(String lat, String lon) async {
    if (lat.isEmpty || lon.isEmpty || lat == 'null' || lon == 'null') {
      Fluttertoast.showToast(
        msg: "Location not available for this specialist",
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
      return;
    }

    final Uri googleMapsUrl = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$lat,$lon");

    try {
      if (!await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) {
        Fluttertoast.showToast(
          msg: "Could not open the map app.",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error opening map: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> viewConsultationTime(String specialistId, String specialistName) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');

      if (urls == null || urls.isEmpty) {
        Fluttertoast.showToast(
          msg: "Server URL not found!",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: CircularProgressIndicator(
            color: Color.fromARGB(255, 18, 82, 98),
          ),
        ),
      );

      var response = await http.post(
        Uri.parse('$urls/user_view_consultation_schedule/'),
        body: {'specialist_id': specialistId},
      );

      Navigator.pop(context); // Close loading dialog

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        List schedules = jsondata['data'];

        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Column(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: Color.fromARGB(255, 18, 82, 98),
                    size: 40,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Consultation Schedule",
                    style: TextStyle(
                      color: Color.fromARGB(255, 18, 82, 98),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    specialistName,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: schedules.isEmpty
                    ? Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No schedule available',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  shrinkWrap: true,
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    var s = schedules[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.fromARGB(255, 18, 82, 98),
                            Color.fromARGB(255, 25, 110, 130),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.calendar_today_rounded,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          "${s['day']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          "${s['start_time']} - ${s['end_time']}",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey[400]!),
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Close",
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookAppointmentPage(
                                specialistId: specialistId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 18, 82, 98),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Book Now",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      } else {
        Fluttertoast.showToast(
          msg: jsondata['message'] ?? "No consultation schedule found",
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog if open
      Fluttertoast.showToast(
        msg: "Error fetching schedule: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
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
          "Eye Specialists",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      hintText: "Search by name",
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color.fromARGB(255, 18, 82, 98),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Color.fromARGB(255, 18, 82, 98),
                          width: 2,
                        ),
                      ),
                      contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (value) {
                      viewEyeSpecialists(search: value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isFetchingNearest
                      ? null
                      : () {
                    setState(() {
                      _isFetchingNearest = true;
                    });
                    viewEyeSpecialists(nearest: true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4DB6AC),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isFetchingNearest
                      ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Row(
                    children: [
                      Icon(Icons.near_me_rounded, size: 18),
                      SizedBox(width: 6),
                      Text("Nearest"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Specialists List
          Expanded(
            child: _isLoading
                ? Center(
              child: CircularProgressIndicator(
                color: Color.fromARGB(255, 18, 82, 98),
              ),
            )
                : id_.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No specialists found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try adjusting your search',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: id_.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor Name
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color.fromARGB(255, 18, 82, 98)
                                    .withOpacity(0.1),
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                color:
                                Color.fromARGB(255, 18, 82, 98),
                                size: 28,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name_[index],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color.fromARGB(
                                          255, 18, 82, 98),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    qualification_[index],
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Divider(height: 1),
                        SizedBox(height: 16),

                        // Details
                        _buildDetailRow(
                          Icons.location_on_outlined,
                          "Place",
                          place_[index],
                          Color(0xFF4DB6AC),
                        ),
                        SizedBox(height: 12),
                        _buildDetailRow(
                          Icons.phone_outlined,
                          "Phone",
                          phone_[index],
                          Color(0xFF66BB6A),
                        ),
                        SizedBox(height: 12),
                        _buildDetailRow(
                          Icons.email_outlined,
                          "Email",
                          email_[index],
                          Color(0xFFEF5350),
                        ),
                        SizedBox(height: 12),
                        _buildDetailRow(
                          Icons.currency_rupee_rounded,
                          "Consultation Fee",
                          "₹${consultationFees_[index]}",
                          Color(0xFFFF8A65),
                        ),

                        SizedBox(height: 16),
                        Divider(height: 1),
                        SizedBox(height: 12),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  openMap(latitude_[index],
                                      longitude_[index]);
                                },
                                icon: Icon(
                                  Icons.location_on_rounded,
                                  size: 18,
                                ),
                                label: Text("Location"),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                  Color.fromARGB(255, 18, 82, 98),
                                  side: BorderSide(
                                    color: Color.fromARGB(
                                        255, 18, 82, 98),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    viewConsultationTime(
                                        id_[index], name_[index]),
                                icon: Icon(
                                  Icons.calendar_month_rounded,
                                  size: 18,
                                ),
                                label: Text("Schedule"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  Color.fromARGB(255, 18, 82, 98),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 18,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}