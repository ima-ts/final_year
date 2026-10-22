// import 'dart:async';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class MyChatPage extends StatefulWidget {
//   final String specialistId;
//   // final String userId;
//   final String title;
//
//   const MyChatPage({
//     super.key,
//     required this.specialistId,
//     // required this.userId,
//     required this.title,
//   });
//
//   @override
//   State<MyChatPage> createState() => _MyChatPageState();
// }
//
// class ChatMessage {
//   String messageContent;
//   String messageType;
//   ChatMessage({required this.messageContent, required this.messageType});
// }
//
// class _MyChatPageState extends State<MyChatPage> {
//   List<ChatMessage> messages = [];
//   TextEditingController teMessage = TextEditingController();
//   Timer? timer;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchMessages();
//     timer = Timer.periodic(const Duration(seconds: 2), (_) => fetchMessages());
//   }
//
//   @override
//   void dispose() {
//     timer?.cancel();
//     super.dispose();
//   }
//
//   Future<void> fetchMessages() async {
//     try {
//       final pref = await SharedPreferences.getInstance();
//       String? baseUrl = pref.getString('url');
//       String? lid = pref.getString('lid').toString();
//
//       if (baseUrl == null) return;
//
//
//       var response = await http.post(
//         Uri.parse('$baseUrl/user_view_chat/'),
//         body: {
//           'from_id': lid,
//           // 'from_id': widget.userId,
//           'to_id': widget.specialistId,
//         },
//       );
//
//       var data = json.decode(response.body);
//       if (data['status'] == 'ok') {
//         List arr = data['data'];
//         List<ChatMessage> newMessages = [];
//
//         for (var msg in arr) {
//           if (msg['from'].toString() == lid) {
//             newMessages.add(ChatMessage(
//               messageContent: msg['msg'],
//               messageType: "sender",
//             ));
//           } else {
//             newMessages.add(ChatMessage(
//               messageContent: msg['msg'],
//               messageType: "receiver",
//             ));
//           }
//         }
//
//         setState(() => messages = newMessages);
//       }
//     } catch (e) {
//       print("Error loading chat: $e");
//     }
//   }
//
//   Future<void> sendMessage() async {
//     String message = teMessage.text.trim();
//     if (message.isEmpty) return;
//
//     try {
//       final pref = await SharedPreferences.getInstance();
//       String? baseUrl = pref.getString('url');
//       String? lid = pref.getString('lid').toString();
//
//       if (baseUrl == null) return;
//
//       var res = await http.post(
//         Uri.parse('$baseUrl/user_send_chat/'),
//         body: {
//           'from_id': lid,
//           'to_id': widget.specialistId,
//           'message': message,
//         },
//       );
//
//       var data = json.decode(res.body);
//       if (data['status'] == 'ok') {
//         teMessage.clear();
//         fetchMessages();
//       }
//     } catch (e) {
//       print("Error sending message: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: true,
//         backgroundColor: Colors.white,
//         elevation: 1.0,
//         title: Text(
//           widget.title.isEmpty ? "Chat with Specialist" : widget.title,
//           style: const TextStyle(color: Colors.black),
//         ),
//         iconTheme: const IconThemeData(color: Colors.black),
//       ),
//       body: Stack(
//         children: [
//           ListView.builder(
//             itemCount: messages.length,
//             shrinkWrap: true,
//             padding: const EdgeInsets.only(top: 10, bottom: 60),
//             itemBuilder: (context, index) {
//               return Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                 child: Align(
//                   alignment: (messages[index].messageType == "receiver"
//                       ? Alignment.topLeft
//                       : Alignment.topRight),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(20),
//                       color: (messages[index].messageType == "receiver"
//                           ? Colors.grey.shade200
//                           : Colors.blue[200]),
//                     ),
//                     padding: const EdgeInsets.all(14),
//                     child: Text(
//                       messages[index].messageContent,
//                       style: const TextStyle(fontSize: 15),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//           Align(
//             alignment: Alignment.bottomLeft,
//             child: Container(
//               padding:
//               const EdgeInsets.only(left: 10, bottom: 10, top: 10, right: 10),
//               height: 60,
//               color: Colors.white,
//               child: Row(
//                 children: <Widget>[
//                   Expanded(
//                     child: TextField(
//                       controller: teMessage,
//                       decoration: const InputDecoration(
//                         hintText: "Write message...",
//                         hintStyle: TextStyle(color: Colors.black54),
//                         border: InputBorder.none,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   FloatingActionButton(
//                     onPressed: sendMessage,
//                     backgroundColor: Colors.cyan,
//                     elevation: 0,
//                     mini: true,
//                     child: const Icon(Icons.send, color: Colors.white, size: 18),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyChatPage extends StatefulWidget {
  final String specialistId;
  final String title;

  const MyChatPage({
    super.key,
    required this.specialistId,
    required this.title,
  });

  @override
  State<MyChatPage> createState() => _MyChatPageState();
}

class ChatMessage {
  String messageContent;
  String messageType;
  String time;
  ChatMessage({
    required this.messageContent,
    required this.messageType,
    required this.time,
  });
}

class _MyChatPageState extends State<MyChatPage> {
  List<ChatMessage> messages = [];
  TextEditingController teMessage = TextEditingController();
  ScrollController _scrollController = ScrollController();
  Timer? timer;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMessages();
    timer = Timer.periodic(const Duration(seconds: 2), (_) => fetchMessages());
  }

  @override
  void dispose() {
    timer?.cancel();
    teMessage.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> fetchMessages() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String? baseUrl = pref.getString('url');
      String? lid = pref.getString('lid').toString();

      if (baseUrl == null) return;

      var response = await http.post(
        Uri.parse('$baseUrl/user_view_chat/'),
        body: {
          'from_id': lid,
          'to_id': widget.specialistId,
        },
      );

      var data = json.decode(response.body);
      if (data['status'] == 'ok') {
        List arr = data['data'];
        List<ChatMessage> newMessages = [];

        for (var msg in arr) {
          if (msg['from'].toString() == lid) {
            newMessages.add(ChatMessage(
              messageContent: msg['msg'],
              messageType: "sender",
              time: msg['time'] ?? "",
            ));
          } else {
            newMessages.add(ChatMessage(
              messageContent: msg['msg'],
              messageType: "receiver",
              time: msg['time'] ?? "",
            ));
          }
        }

        setState(() {
          messages = newMessages;
          isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      print("Error loading chat: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> sendMessage() async {
    String message = teMessage.text.trim();
    if (message.isEmpty) return;

    try {
      final pref = await SharedPreferences.getInstance();
      String? baseUrl = pref.getString('url');
      String? lid = pref.getString('lid').toString();

      if (baseUrl == null) return;

      var res = await http.post(
        Uri.parse('$baseUrl/user_send_chat/'),
        body: {
          'from_id': lid,
          'to_id': widget.specialistId,
          'message': message,
        },
      );

      var data = json.decode(res.body);
      if (data['status'] == 'ok') {
        teMessage.clear();
        fetchMessages();
      }
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  Widget _buildMessage(ChatMessage message, int index) {
    bool isSender = message.messageType == "sender";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment:
        isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSender) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 18, 82, 98),
                    Color.fromARGB(255, 25, 110, 130),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medical_services_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
              isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: isSender
                        ? LinearGradient(
                      colors: [
                        Color.fromARGB(255, 18, 82, 98),
                        Color.fromARGB(255, 25, 110, 130),
                      ],
                    )
                        : null,
                    color: isSender ? null : Colors.grey[100],
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(isSender ? 18 : 4),
                      bottomRight: Radius.circular(isSender ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Text(
                    message.messageContent,
                    style: TextStyle(
                      color: isSender ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
                if (message.time.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(
                    message.time,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isSender) ...[
            SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(0xFF42A5F5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        leading: BackButton(color: Colors.white),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medical_services_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title.isEmpty ? "Eye Specialist" : widget.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Online",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 18, 82, 98).withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: isLoading
                  ? Center(
                child: CircularProgressIndicator(
                  color: Color.fromARGB(255, 18, 82, 98),
                ),
              )
                  : messages.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.fromARGB(255, 18, 82, 98),
                            Color.fromARGB(255, 25, 110, 130),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Start a conversation",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Send a message to your specialist",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(
                    top: 16, bottom: 16, left: 0, right: 0),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return _buildMessage(messages[index], index);
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: TextField(
                          controller: teMessage,
                          decoration: InputDecoration(
                            hintText: "Type a message...",
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 20,
                            ),
                          ),
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (value) => sendMessage(),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.fromARGB(255, 18, 82, 98),
                            Color.fromARGB(255, 25, 110, 130),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromARGB(255, 18, 82, 98)
                                .withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(Icons.send_rounded, color: Colors.white),
                        onPressed: sendMessage,
                        iconSize: 24,
                      ),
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
