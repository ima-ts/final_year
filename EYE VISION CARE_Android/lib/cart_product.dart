


import 'dart:convert';
import 'package:eye_vision_care/product_payment.dart';
import 'package:eye_vision_care/product_all_payment.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewCartPage extends StatefulWidget {
  const ViewCartPage({super.key});

  @override
  State<ViewCartPage> createState() => _ViewCartPageState();
}

class _ViewCartPageState extends State<ViewCartPage> {
  List<Map<String, dynamic>> cartItems = [];
  double totalAmount = 0.0;
  int totalQuantity = 0;
  String serverUrl = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCart();
  }

  Future<void> fetchCart() async {
    setState(() {
      isLoading = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      serverUrl = sh.getString('url') ?? '';
      String? userId = sh.getString('lid');

      if (serverUrl.isEmpty || userId == null) {
        Fluttertoast.showToast(msg: "Server URL or User not found!");
        setState(() {
          isLoading = false;
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$serverUrl/user_view_cart/'),
        body: {'user_id': userId},
      );

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        List<Map<String, dynamic>> items = [];
        int quantitySum = 0;

        for (var item in jsondata['data']) {
          int q = int.parse(item['quantity'].toString());
          quantitySum += q;

          items.add({
            'cart_id': item['cart_id'],
            'product_id': item['product_id'],
            'product_name': item['product_name'],
            'price': item['price'].toString(),
            'quantity': q,
            'subtotal': item['subtotal'].toString(),
            'image': item['image'].toString(),
            'date': item['date'],
          });
        }

        setState(() {
          cartItems = items;
          totalQuantity = quantitySum;
          totalAmount = jsondata['total_amount'] is String
              ? double.parse(jsondata['total_amount'])
              : jsondata['total_amount'].toDouble();
          isLoading = false;
        });
      } else {
        Fluttertoast.showToast(msg: jsondata['message']);
        setState(() {
          cartItems.clear();
          totalQuantity = 0;
          totalAmount = 0.0;
          isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> removeFromCart(String cartId) async {
    try {
      var response = await http.post(
        Uri.parse('$serverUrl/user_remove_from_cart/'),
        body: {'cart_id': cartId},
      );

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: jsondata['message'],
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        fetchCart();
      } else {
        Fluttertoast.showToast(msg: "Failed to remove item");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
    }
  }

  void buySingleItem(String cartId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductPaymentPage(cartId: cartId),
      ),
    );
  }

  void placeOrderAll() {
    if (cartItems.isEmpty) {
      Fluttertoast.showToast(msg: "Cart is empty!");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductAllPaymentPage(totalAmount: totalAmount),
      ),
    );
  }

  Widget buildCartItemCard(Map<String, dynamic> item) {
    String imageUrl = item['image'].toString().startsWith('http')
        ? item['image']
        : serverUrl + item['image'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 90,
                height: 90,
                color: Colors.grey[100],
                child: item['image'] != ''
                    ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Icon(Icons.image_not_supported,
                        size: 40, color: Colors.grey[400]),
                  ),
                )
                    : Center(
                  child: Icon(Icons.image_not_supported,
                      size: 40, color: Colors.grey[400]),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['product_name'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color.fromARGB(255, 18, 82, 98),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.currency_rupee, size: 14, color: Colors.grey[600]),
                      Text(
                        item['price'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(0xFF42A5F5).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "Qty: ${item['quantity']}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF42A5F5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        "Subtotal: ",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        "₹${item['subtotal']}",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF66BB6A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Action Buttons Column
            Column(
              children: [
                // Delete Button
                Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFEF5350).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_rounded, color: Color(0xFFEF5350)),
                    iconSize: 22,
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: Text("Remove Item?"),
                          content: Text(
                            "Are you sure you want to remove this item from cart?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                removeFromCart(item['cart_id'].toString());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFEF5350),
                                foregroundColor: Colors.white,
                              ),
                              child: Text("Remove"),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 8),
                // Buy Button
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color.fromARGB(255, 18, 82, 98),
                        Color.fromARGB(255, 25, 110, 130),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => buySingleItem(item['cart_id'].toString()),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                          "Buy",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.shopping_cart_rounded, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              "My Cart",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
            ),
            if (totalQuantity > 0) ...[
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFFFFA726),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  totalQuantity.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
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
          : cartItems.isEmpty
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
                Icons.shopping_cart_outlined,
                size: 80,
                color: Color.fromARGB(255, 18, 82, 98).withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24),
            Text(
              "Your Cart is Empty",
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
                "Add some products to your cart and they will appear here",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.shopping_bag_rounded),
              label: Text("Browse Products"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 18, 82, 98),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Cart Items List
          Expanded(
            child: RefreshIndicator(
              color: Color.fromARGB(255, 18, 82, 98),
              onRefresh: fetchCart,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  return buildCartItemCard(cartItems[index]);
                },
              ),
            ),
          ),

          // Total & Checkout Section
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
                children: [
                  // Price Breakdown
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 18, 82, 98)
                          .withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total Items:",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              "$totalQuantity",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Divider(),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total Amount:",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 18, 82, 98),
                              ),
                            ),
                            Text(
                              "₹${totalAmount.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF66BB6A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  // Checkout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: placeOrderAll,
                      icon: Icon(Icons.shopping_bag_rounded, size: 22),
                      label: Text(
                        "Place Order",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF66BB6A),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
