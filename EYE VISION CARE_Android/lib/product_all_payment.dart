
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductAllPaymentPage extends StatefulWidget {
  final double totalAmount;
  const ProductAllPaymentPage({super.key, required this.totalAmount});

  @override
  State<ProductAllPaymentPage> createState() => _ProductAllPaymentPageState();
}

class _ProductAllPaymentPageState extends State<ProductAllPaymentPage> {
  late Razorpay _razorpay;
  TextEditingController addressController = TextEditingController();
  String serverUrl = '';
  String _currentAddress = '';
  int cartItemCount = 0;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _loadServerUrl();
    _getCartCount();
  }

  @override
  void dispose() {
    _razorpay.clear();
    addressController.dispose();
    super.dispose();
  }

  void _loadServerUrl() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    serverUrl = sh.getString('url') ?? '';
    if (serverUrl.isEmpty) {
      Fluttertoast.showToast(msg: "Server URL not found!");
    }
  }

  void _getCartCount() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? userId = sh.getString('lid');
    String? urls = sh.getString('url');

    if (urls != null && userId != null) {
      try {
        var response = await http.post(
          Uri.parse('$urls/user_view_cart/'),
          body: {'user_id': userId},
        );
        var jsondata = json.decode(response.body);
        if (jsondata['status'] == 'ok') {
          setState(() {
            cartItemCount = jsondata['data'].length;
          });
        }
      } catch (e) {
        // Silently fail - count will remain 0
      }
    }
  }

  void _openRazorpayCheckout() {
    String address = addressController.text.trim();
    if (address.isEmpty) {
      Fluttertoast.showToast(msg: "Please enter delivery address");
      return;
    }

    int amountInPaise = (widget.totalAmount * 100).toInt();

    var options = {
      'key': 'rzp_test_HKCAwYtLt0rwQe',
      'amount': amountInPaise,
      'name': 'All Cart Products',
      'description': 'Payment for all cart items',
      'timeout': 300,
      'prefill': {'contact': '9999999999', 'email': 'test@example.com'},
      'external': {
        'wallets': ['paytm']
      }
    };

    _currentAddress = address;
    try {
      _razorpay.open(options);
    } catch (e) {
      Fluttertoast.showToast(msg: "Error opening payment: $e");
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? userId = sh.getString('lid');

      var res = await http.post(
        Uri.parse('$serverUrl/user_buy_all_products/'),
        body: {
          'user_id': userId ?? '',
          'address': _currentAddress,
          'amount': widget.totalAmount.toString(),
          'payment_id': response.paymentId ?? '',
        },
      );

      var jsondata = json.decode(res.body);
      if (jsondata['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: jsondata['message'],
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        Navigator.pop(context, true);
      } else {
        Fluttertoast.showToast(msg: jsondata['message']);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(
      msg: "Payment failed: ${response.message}",
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Fluttertoast.showToast(msg: "Wallet selected: ${response.walletName}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Complete Order",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Card
                  Container(
                    margin: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, 18, 82, 98),
                          Color.fromARGB(255, 25, 110, 130),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.shopping_cart_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Cart Order Summary",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      cartItemCount > 0
                                          ? "$cartItemCount items in cart"
                                          : "Multiple items",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Total Amount",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "₹${widget.totalAmount.toStringAsFixed(2)}",
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF66BB6A).withOpacity(0.3),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Delivery Address Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: Color.fromARGB(255, 18, 82, 98),
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Delivery Address",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 18, 82, 98),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color.fromARGB(255, 18, 82, 98)
                                  .withOpacity(0.3),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: addressController,
                            decoration: InputDecoration(
                              hintText:
                              "Enter your complete delivery address",
                              hintStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(16),
                            ),
                            maxLines: 4,
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Benefits Card
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 16),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.local_shipping_rounded,
                              color: Color.fromARGB(255, 18, 82, 98),
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Order Benefits",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 18, 82, 98),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildBenefitRow(
                            Icons.verified_rounded, "Secure Payment"),
                        SizedBox(height: 10),
                        _buildBenefitRow(
                            Icons.local_shipping_rounded, "Fast Delivery"),
                        SizedBox(height: 10),
                        _buildBenefitRow(
                            Icons.assignment_return_rounded, "Easy Returns"),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Secure Payment Notice
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF42A5F5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Color(0xFF42A5F5).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            color: Color(0xFF42A5F5),
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Secure payment powered by Razorpay",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF42A5F5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Pay Now Button (Fixed at Bottom)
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
            padding: EdgeInsets.all(16),
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Total Payment",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            "₹${widget.totalAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 18, 82, 98),
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF66BB6A),
                        size: 28,
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _openRazorpayCheckout,
                    icon: Icon(Icons.payment_rounded, size: 22),
                    label: Text(
                      "Proceed to Payment",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF66BB6A),
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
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

  Widget _buildBenefitRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: Color(0xFF66BB6A),
          size: 18,
        ),
        SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
