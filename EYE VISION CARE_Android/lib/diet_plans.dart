

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DietPlanPage extends StatefulWidget {
  final String bookingId;
  const DietPlanPage({super.key, required this.bookingId});

  @override
  State<DietPlanPage> createState() => _DietPlanPageState();
}

class _DietPlanPageState extends State<DietPlanPage> {
  List dietPlans = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDietPlans();
  }

  Future<void> fetchDietPlans() async {
    setState(() {
      isLoading = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? urls = sh.getString('url');

    var response = await http.post(
      Uri.parse('$urls/user_view_diet_plans/'),
      body: {'booking_id': widget.bookingId},
    );

    var data = json.decode(response.body);

    if (data['status'] == 'ok') {
      setState(() {
        dietPlans = data['data'];
        isLoading = false;
      });
    } else {
      setState(() {
        dietPlans = [];
        isLoading = false;
      });
    }
  }

  Color _getDietTypeColor(String dietType) {
    switch (dietType.toLowerCase()) {
      case 'breakfast':
        return Color(0xFFFFA726);
      case 'lunch':
        return Color(0xFF66BB6A);
      case 'dinner':
        return Color(0xFF42A5F5);
      case 'snacks':
        return Color(0xFFAB47BC);
      case 'general':
        return Color(0xFF26C6DA);
      default:
        return Color(0xFF78909C);
    }
  }

  IconData _getDietTypeIcon(String dietType) {
    switch (dietType.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast_rounded;
      case 'lunch':
        return Icons.lunch_dining_rounded;
      case 'dinner':
        return Icons.dinner_dining_rounded;
      case 'snacks':
        return Icons.fastfood_rounded;
      case 'general':
        return Icons.restaurant_menu_rounded;
      default:
        return Icons.restaurant_rounded;
    }
  }

  Widget buildDietCard(Map diet, int index) {
    Color dietColor = _getDietTypeColor(diet['diet_type'] ?? '');
    IconData dietIcon = _getDietTypeIcon(diet['diet_type'] ?? '');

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
              // Header with Icon and Diet Type
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: dietColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: dietColor.withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      dietIcon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: dietColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: dietColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            (diet['diet_type'] ?? 'General').toUpperCase(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Colors.white70,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              diet['date'] ?? 'N/A',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Diet Details Section
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.restaurant_rounded,
                          color: Color(0xFF66BB6A),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Recommended Foods",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      diet['diet_details'] ?? 'No diet details provided',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12),

              // Description/Instructions Section
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notes_rounded,
                          color: Color(0xFFFF8A65),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Additional Notes",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      diet['description'] ?? 'No additional notes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Nutrition Tip Banner
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dietColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: dietColor.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tips_and_updates_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Stay hydrated and follow portion guidelines",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Diet Plans",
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
          : dietPlans.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 18, 82, 98).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.restaurant_menu_outlined,
                size: 80,
                color: Color.fromARGB(255, 18, 82, 98).withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24),
            Text(
              "No Diet Plans Yet",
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
                "Your nutritionist will create personalized diet plans for your eye health",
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
          : Column(
        children: [
          // Header Info Card
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE8F5E9),
                  Color(0xFFC8E6C9),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.eco_rounded,
                    color: Color(0xFF66BB6A),
                    size: 28,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Healthy Eyes, Healthy Life",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Follow these nutrition plans for better eye health",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Diet Plans List
          Expanded(
            child: RefreshIndicator(
              color: Color.fromARGB(255, 18, 82, 98),
              onRefresh: fetchDietPlans,
              child: ListView.builder(
                padding: EdgeInsets.only(bottom: 12),
                itemCount: dietPlans.length,
                itemBuilder: (context, index) {
                  return buildDietCard(dietPlans[index], index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
