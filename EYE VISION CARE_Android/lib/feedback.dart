
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'home.dart';

void main() {
  runApp(const FeedbackScreen());
}

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feedback',
      theme: ThemeData(
        colorScheme:
        ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 18, 82, 98)),
        useMaterial3: true,
      ),
      home: const FeedbackPage(title: 'My Feedback'),
    );
  }
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.title});
  final String title;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  List<String> id_ = [];
  List<String> feedback_ = [];
  List<String> date_ = [];

  TextEditingController feedbackController = TextEditingController();
  bool isLoading = true;
  bool isSending = false;

  @override
  void initState() {
    super.initState();
    user_view_feedback();
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  Future<void> user_view_feedback() async {
    setState(() {
      isLoading = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';

    String url = '$urls/user_view_feedback/';

    var response = await http.post(Uri.parse(url), body: {'lid': lid});
    var jsondata = json.decode(response.body);

    if (jsondata['status'] == 'ok') {
      List<String> id = [];
      List<String> feedback = [];
      List<String> date = [];

      var arr = jsondata["data"];
      for (var f in arr) {
        id.add(f['id'].toString());
        feedback.add(f['feedback'].toString());
        date.add(f['submitted_date'].toString());
      }

      setState(() {
        id_ = id;
        feedback_ = feedback;
        date_ = date;
        isLoading = false;
      });
    } else {
      Fluttertoast.showToast(msg: 'No feedbacks found');
      setState(() {
        id_ = [];
        feedback_ = [];
        date_ = [];
        isLoading = false;
      });
    }
  }

  void _sendFeedback() async {
    String feedbackText = feedbackController.text.trim();
    if (feedbackText.isEmpty) {
      Fluttertoast.showToast(msg: "Please enter your feedback");
      return;
    }

    setState(() {
      isSending = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? lid = sh.getString('lid');

    if (url == null) {
      Fluttertoast.showToast(msg: "URL not found in SharedPreferences");
      setState(() {
        isSending = false;
      });
      return;
    }

    Uri apiUrl = Uri.parse('$url/user_send_feedback/');

    var response = await http.post(apiUrl, body: {
      'feedback': feedbackText,
      'lid': lid ?? '',
    });

    setState(() {
      isSending = false;
    });

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      if (jsonData['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: 'Feedback submitted successfully',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        feedbackController.clear();
        await user_view_feedback();
      } else {
        Fluttertoast.showToast(
            msg: jsonData['message'] ?? 'Failed to send feedback');
      }
    } else {
      Fluttertoast.showToast(msg: 'Network Error: ${response.statusCode}');
    }
  }

  Widget buildFeedbackCard(int index) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              // Header with Icon
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.rate_review_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Feedback #${id_[index]}",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Colors.white70,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              date_[index],
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF66BB6A).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color(0xFF66BB6A).withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "Submitted",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Feedback Text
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
                          Icons.chat_bubble_outline_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Your Feedback",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      feedback_[index],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12),

              // Thank You Note
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFEF5350),
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Thank you for your valuable feedback!",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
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
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: BackButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeNewPage(title: '')),
              );
            },
            color: Colors.white,
          ),
          backgroundColor: const Color.fromARGB(255, 18, 82, 98),
          elevation: 0,
          title: Text(
            "My Feedback",
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
        body: Column(
          children: [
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
                        Icons.rate_review_outlined,
                        size: 80,
                        color: Color.fromARGB(255, 18, 82, 98)
                            .withOpacity(0.5),
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      "No Feedback Yet",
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
                        "Share your thoughts and help us improve our service",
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
                onRefresh: user_view_feedback,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: id_.length,
                  itemBuilder: (context, index) {
                    return buildFeedbackCard(index);
                  },
                ),
              ),
            ),

            // Fixed bottom feedback input & send button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.feedback_rounded,
                          color: Color.fromARGB(255, 18, 82, 98),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Share Your Feedback",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 18, 82, 98),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Color.fromARGB(255, 18, 82, 98)
                                    .withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: feedbackController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText: "Tell us what you think...",
                                hintStyle: TextStyle(fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color.fromARGB(255, 18, 82, 98),
                                Color.fromARGB(255, 25, 110, 130),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromARGB(255, 18, 82, 98)
                                    .withOpacity(0.3),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: isSending ? null : _sendFeedback,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isSending
                                ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            )
                                : Row(
                              children: [
                                Icon(Icons.send_rounded, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  "Send",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
