// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ViewOrdersPage extends StatefulWidget {
//   const ViewOrdersPage({super.key});
//
//   @override
//   State<ViewOrdersPage> createState() => _ViewOrdersPageState();
// }
//
// class _ViewOrdersPageState extends State<ViewOrdersPage> {
//   List<Map<String, dynamic>> orders = [];
//   String serverUrl = '';
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchOrders();
//   }
//
//   Future<void> fetchOrders() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? urls = sh.getString('url');
//       serverUrl = urls ?? '';
//
//       String? userId = sh.getString('lid');
//       if (serverUrl.isEmpty || userId == null) {
//         Fluttertoast.showToast(msg: "Server URL or User ID not found!");
//         return;
//       }
//
//       var response = await http.post(
//         Uri.parse('$serverUrl/user_view_orders/'),
//         body: {'user_id': userId},
//       );
//
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> orderList = [];
//
//         for (var order in jsonData['data']) {
//           orderList.add({
//             'order_id': order['order_id'],
//             'product_id': order['product_id'],
//             'product_name': order['product_name'],
//             'price': order['price'],
//             'quantity': order['quantity'],
//             'status': order['status'],
//             'address': order['address'],
//             'date': order['date'],
//             'rated': order['rated'] ?? false,
//             'image': order['image'] != null ? '$serverUrl${order['image']}' : '',
//           });
//         }
//
//         setState(() {
//           orders = orderList;
//           isLoading = false;
//         });
//       } else {
//         Fluttertoast.showToast(msg: jsonData['message']);
//         setState(() {
//           orders = [];
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error fetching orders: $e");
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   void openRatingDialog(String productId, bool alreadyRated) {
//     if (alreadyRated) {
//       Fluttertoast.showToast(msg: "You have already rated this product!");
//       return;
//     }
//
//     double rating = 0.0;
//     TextEditingController reviewController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setStateDialog) => AlertDialog(
//           title: const Text("Rate Product"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text("Select Rating:"),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(5, (index) {
//                   return GestureDetector(
//                     onTapDown: (details) {
//                       setStateDialog(() {
//                         rating = index + 1.0;
//                       });
//                     },
//                     child: Icon(
//                       index + 1 <= rating ? Icons.star : Icons.star_border,
//                       color: Colors.amber,
//                       size: 30,
//                     ),
//                   );
//                 }),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: reviewController,
//                 decoration: const InputDecoration(
//                   hintText: "Write a review",
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 if (rating == 0) {
//                   Fluttertoast.showToast(msg: "Please select a rating");
//                   return;
//                 }
//                 submitRating(productId, rating, reviewController.text);
//                 Navigator.pop(context);
//               },
//               child: const Text("Submit"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<void> submitRating(String productId, double rating, String review) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? userId = sh.getString('lid');
//       if (serverUrl.isEmpty || userId == null || productId.isEmpty) {
//         Fluttertoast.showToast(msg: "Server URL, User ID, or Product ID not found!");
//         return;
//       }
//
//       var response = await http.post(
//         Uri.parse('$serverUrl/user_rate_product/'),
//         body: {
//           'user_id': userId,
//           'product_id': productId,
//           'rating': rating.toString(),
//           'review': review,
//         },
//       );
//
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         Fluttertoast.showToast(msg: jsonData['message']);
//         fetchOrders(); // Refresh orders to mark as rated
//       } else {
//         Fluttertoast.showToast(msg: jsonData['message']);
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error submitting rating: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("My Orders"),
//         backgroundColor: const Color.fromARGB(255, 18, 82, 98),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : orders.isEmpty
//           ? const Center(
//           child: Text(
//             "No orders found",
//             style: TextStyle(fontSize: 18, color: Colors.grey),
//           ))
//           : ListView.separated(
//         itemCount: orders.length,
//         separatorBuilder: (_, __) => const SizedBox(height: 8),
//         itemBuilder: (context, index) {
//           var order = orders[index];
//
//           return Card(
//             margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(8),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Product Image
//                   if (order['image'] != '')
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.network(
//                         order['image'],
//                         height: 150,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) {
//                           return Container(
//                             height: 150,
//                             color: Colors.grey[300],
//                             child: const Center(child: Icon(Icons.broken_image)),
//                           );
//                         },
//                       ),
//                     ),
//                   const SizedBox(height: 8),
//                   Text(
//                     order['product_name'],
//                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                   ),
//                   const SizedBox(height: 5),
//                   Text("Price: ₹${order['price']}"),
//                   Text("Quantity: ${order['quantity']}"),
//                   Text("Status: ${order['status']}"),
//                   Text("Address: ${order['address']}"),
//                   Text("Date: ${order['date']}"),
//                   const SizedBox(height: 8),
//                   ElevatedButton(
//                     onPressed: () =>
//                         openRatingDialog(order['product_id'].toString(), order['rated']),
//                     child: Text(order['rated'] ? "Already Rated" : "Rate Product"),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }




import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewOrdersPage extends StatefulWidget {
  const ViewOrdersPage({super.key});

  @override
  State<ViewOrdersPage> createState() => _ViewOrdersPageState();
}

class _ViewOrdersPageState extends State<ViewOrdersPage> {
  List<Map<String, dynamic>> orders = [];
  String serverUrl = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() {
      isLoading = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');
      serverUrl = urls ?? '';

      String? userId = sh.getString('lid');
      if (serverUrl.isEmpty || userId == null) {
        Fluttertoast.showToast(msg: "Server URL or User ID not found!");
        setState(() {
          isLoading = false;
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$serverUrl/user_view_orders/'),
        body: {'user_id': userId},
      );

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List<Map<String, dynamic>> orderList = [];

        for (var order in jsonData['data']) {
          orderList.add({
            'order_id': order['order_id'],
            'product_id': order['product_id'],
            'product_name': order['product_name'],
            'price': order['price'],
            'quantity': order['quantity'],
            'status': order['status'],
            'address': order['address'],
            'date': order['date'],
            'rated': order['rated'] ?? false,
            'image':
            order['image'] != null ? '$serverUrl${order['image']}' : '',
          });
        }

        setState(() {
          orders = orderList;
          isLoading = false;
        });
      } else {
        Fluttertoast.showToast(msg: jsonData['message']);
        setState(() {
          orders = [];
          isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching orders: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Color(0xFF66BB6A);
      case 'shipped':
      case 'processing':
        return Color(0xFF42A5F5);
      case 'pending':
        return Color(0xFFFFA726);
      case 'cancelled':
        return Color(0xFFEF5350);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Icons.check_circle_rounded;
      case 'shipped':
        return Icons.local_shipping_rounded;
      case 'processing':
        return Icons.hourglass_bottom_rounded;
      case 'pending':
        return Icons.pending_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  void openRatingDialog(String productId, bool alreadyRated, String productName) {
    if (alreadyRated) {
      Fluttertoast.showToast(msg: "You have already rated this product!");
      return;
    }

    double rating = 0.0;
    TextEditingController reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.white, Color(0xFFF5F5F5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFA726),
                      size: 28,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Rate Product",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 18, 82, 98),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  productName,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 20),
                const Text(
                  "Select Rating:",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setStateDialog(() {
                          rating = index + 1.0;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          index + 1 <= rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: Color(0xFFFFA726),
                          size: 40,
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                      Color.fromARGB(255, 18, 82, 98).withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: reviewController,
                    decoration: InputDecoration(
                      hintText: "Write your review (optional)",
                      hintStyle: TextStyle(fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(12),
                    ),
                    maxLines: 3,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Color.fromARGB(255, 18, 82, 98),
                          side: BorderSide(
                            color: Color.fromARGB(255, 18, 82, 98),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text("Cancel"),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (rating == 0) {
                            Fluttertoast.showToast(
                                msg: "Please select a rating");
                            return;
                          }
                          submitRating(
                              productId, rating, reviewController.text);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFFA726),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text("Submit Rating"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> submitRating(
      String productId, double rating, String review) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? userId = sh.getString('lid');
      if (serverUrl.isEmpty || userId == null || productId.isEmpty) {
        Fluttertoast.showToast(
            msg: "Server URL, User ID, or Product ID not found!");
        return;
      }

      var response = await http.post(
        Uri.parse('$serverUrl/user_rate_product/'),
        body: {
          'user_id': userId,
          'product_id': productId,
          'rating': rating.toString(),
          'review': review,
        },
      );

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: jsonData['message'],
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        fetchOrders();
      } else {
        Fluttertoast.showToast(msg: jsonData['message']);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error submitting rating: $e");
    }
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    Color statusColor = _getStatusColor(order['status']);
    IconData statusIcon = _getStatusIcon(order['status']);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          if (order['image'] != '')
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey[100],
                child: Image.network(
                  order['image'],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image,
                              size: 50, color: Colors.grey[400]),
                          SizedBox(height: 8),
                          Text(
                            "Image not available",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name & Status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order['product_name'],
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 18, 82, 98),
                        ),
                      ),
                    ),
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(statusIcon, size: 14, color: statusColor),
                          SizedBox(width: 4),
                          Text(
                            order['status'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Order Details Container
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                          Icons.shopping_bag_rounded, "Order ID", "#${order['order_id']}"),
                      SizedBox(height: 8),
                      _buildDetailRow(Icons.currency_rupee_rounded, "Price",
                          "₹${order['price']}"),
                      SizedBox(height: 8),
                      _buildDetailRow(Icons.inventory_2_rounded, "Quantity",
                          "${order['quantity']}"),
                      SizedBox(height: 8),
                      _buildDetailRow(Icons.calendar_today_rounded, "Order Date",
                          order['date']),
                    ],
                  ),
                ),

                SizedBox(height: 12),

                // Delivery Address
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFF42A5F5).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Color(0xFF42A5F5).withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF42A5F5),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Delivery Address",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF42A5F5),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              order['address'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16),

                // Rate Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: order['rated']
                        ? null
                        : () => openRatingDialog(
                        order['product_id'].toString(),
                        order['rated'],
                        order['product_name']),
                    icon: Icon(
                      order['rated']
                          ? Icons.check_circle_rounded
                          : Icons.star_rounded,
                      size: 20,
                    ),
                    label: Text(
                      order['rated'] ? "Already Rated" : "Rate Product",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: order['rated']
                          ? Colors.grey[300]
                          : Color(0xFFFFA726),
                      foregroundColor:
                      order['rated'] ? Colors.grey[600] : Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: order['rated'] ? 0 : 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        SizedBox(width: 8),
        SizedBox(
          width: 90,
          child: Text(
            "$label:",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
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
          "My Orders",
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
          : orders.isEmpty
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
                Icons.shopping_bag_outlined,
                size: 80,
                color: Color.fromARGB(255, 18, 82, 98)
                    .withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24),
            Text(
              "No Orders Yet",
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
                "Your order history will appear here once you make a purchase",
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
        onRefresh: fetchOrders,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 8),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return buildOrderCard(orders[index]);
          },
        ),
      ),
    );
  }
}
