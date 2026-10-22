
import 'dart:convert';
import 'package:eye_vision_care/products.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:location/location.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewStores extends StatefulWidget {
  const ViewStores({super.key});

  @override
  State<ViewStores> createState() => _ViewStoresState();
}

class _ViewStoresState extends State<ViewStores> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> place_ = [];
  List<String> phone_ = [];
  List<String> email_ = [];
  List<String> latitude_ = [];
  List<String> longitude_ = [];

  Location location = Location();
  LocationData? currentPosition;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getCurrentLocation().then((_) {
      viewStores();
    });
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

      Fluttertoast.showToast(
          msg:
          "Location: ${loc.latitude?.toStringAsFixed(3)}, ${loc.longitude?.toStringAsFixed(3)}");
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed to get location: $e');
    }
  }

  Future<void> viewStores({String distance = ''}) async {
    setState(() {
      isLoading = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');

      if (urls == null || urls.isEmpty) {
        Fluttertoast.showToast(msg: "Server URL not found!");
        setState(() {
          isLoading = false;
        });
        return;
      }

      if (currentPosition == null) {
        await getCurrentLocation();
      }

      var body = {
        'latitude': currentPosition?.latitude.toString() ?? '',
        'longitude': currentPosition?.longitude.toString() ?? '',
      };

      if (distance.isNotEmpty) {
        body['distance_km'] = distance;
      }

      var response =
      await http.post(Uri.parse('$urls/user_view_store/'), body: body);
      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        List<String> id = [];
        List<String> name = [];
        List<String> place = [];
        List<String> phone = [];
        List<String> email = [];
        List<String> lat = [];
        List<String> lon = [];

        var arr = jsondata["data"];
        for (var s in arr) {
          if (s['latitude'] != null &&
              s['longitude'] != null &&
              s['latitude'].toString().isNotEmpty &&
              s['longitude'].toString().isNotEmpty &&
              s['latitude'].toString().toLowerCase() != "null" &&
              s['longitude'].toString().toLowerCase() != "null") {
            id.add(s['store_id'].toString());
            name.add(s['store_name'].toString());
            place.add(s['place'].toString());
            phone.add(s['phone'].toString());
            email.add(s['email'].toString());
            lat.add(s['latitude'].toString());
            lon.add(s['longitude'].toString());
          }
        }

        setState(() {
          id_ = id;
          name_ = name;
          place_ = place;
          phone_ = phone;
          email_ = email;
          latitude_ = lat;
          longitude_ = lon;
          isLoading = false;
        });
      } else {
        Fluttertoast.showToast(msg: "No stores found");
        setState(() {
          id_.clear();
          name_.clear();
          place_.clear();
          phone_.clear();
          email_.clear();
          latitude_.clear();
          longitude_.clear();
          isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Network error: ${e.toString()}");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> openMap(String lat, String lon) async {
    try {
      final double? latitude = double.tryParse(lat.trim());
      final double? longitude = double.tryParse(lon.trim());

      if (latitude == null || longitude == null) {
        Fluttertoast.showToast(msg: "Invalid location coordinates");
        return;
      }

      final Uri googleMapUrl = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');

      if (!await launchUrl(
        googleMapUrl,
        mode: LaunchMode.externalApplication,
      )) {
        Fluttertoast.showToast(msg: "Could not open the map.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error opening map: $e");
    }
  }

  Widget buildStoreCard(int index) {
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
              // Store Header
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.store_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name_[index],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Store Details Container
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.location_on_rounded, "Location",
                        place_[index], Color(0xFFEF5350)),
                    SizedBox(height: 10),
                    _buildInfoRow(Icons.phone_rounded, "Phone", phone_[index],
                        Color(0xFF66BB6A)),
                    SizedBox(height: 10),
                    _buildInfoRow(Icons.email_rounded, "Email", email_[index],
                        Color(0xFF42A5F5)),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        String lat = latitude_[index];
                        String lon = longitude_[index];

                        if (lat.isNotEmpty &&
                            lon.isNotEmpty &&
                            lat.toLowerCase() != "null" &&
                            lon.toLowerCase() != "null") {
                          await openMap(lat, lon);
                        } else {
                          Fluttertoast.showToast(
                              msg: "Store location not available");
                        }
                      },
                      icon: Icon(Icons.map_rounded, size: 20),
                      label: Text("Location"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ViewProductsPage(storeId: id_[index]),
                          ),
                        );
                      },
                      icon: Icon(Icons.shopping_bag_rounded, size: 20),
                      label: Text("Products"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFFA726),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            "$label:",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Eye Care Stores",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Filter Button
          Container(
            width: double.infinity,
            margin: EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () async {
                await viewStores(distance: "5");
                Fluttertoast.showToast(msg: "Showing stores within 5 km");
              },
              icon: Icon(Icons.near_me_rounded, size: 20),
              label: Text(
                "Find Nearest Stores (5 km)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF66BB6A),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),

          // Stores List
          Expanded(
            child: isLoading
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
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 18, 82, 98)
                          .withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.store_mall_directory_outlined,
                      size: 80,
                      color: Color.fromARGB(255, 18, 82, 98)
                          .withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    "No Stores Found",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 12),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Try adjusting your search radius or check your location settings",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              color: Color.fromARGB(255, 18, 82, 98),
              onRefresh: () => viewStores(),
              child: ListView.builder(
                padding: EdgeInsets.only(bottom: 12),
                itemCount: id_.length,
                itemBuilder: (context, index) {
                  return buildStoreCard(index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
