import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingPaymentPage extends StatefulWidget {
  final String bookingId; // ✅ Booking ID
  final String amount; // ✅ Specialist consultation fee

  const BookingPaymentPage({super.key, required this.bookingId, required this.amount});

  @override
  State<BookingPaymentPage> createState() => _BookingPaymentPageState();
}

class _BookingPaymentPageState extends State<BookingPaymentPage> {
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout() {
    int amountInPaise = (double.parse(widget.amount) * 100).toInt();

    var options = {
      'key': 'rzp_test_HKCAwYtLt0rwQe', // Replace with your Razorpay key
      'amount': amountInPaise,
      'name': 'Consultation Payment',
      'description': 'Payment for eye consultation',
      'timeout': 300,
      'prefill': {
        'contact': '9999999999',
        'email': 'test@example.com',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    _razorpay.open(options);
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? urls = sh.getString('url');
    String? lid = sh.getString('lid');

    if (urls == null || lid == null) {
      Fluttertoast.showToast(msg: "Missing user/session data");
      return;
    }

    String url = "$urls/user_booking_payment/"; // Django API

    var res = await http.post(Uri.parse(url), body: {
      'lid': lid,
      'booking_id': widget.bookingId,
    });

    var jsondata = json.decode(res.body);

    if (jsondata['status'] == 'ok') {
      Fluttertoast.showToast(msg: "✅ Payment successful!");
      if (mounted) {
        Navigator.pop(context, true); // go back with success
      }
    } else {
      Fluttertoast.showToast(msg: jsondata['message'] ?? "❌ Payment failed on server");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(
        msg: "❌ Payment failed: ${response.message ?? response.code.toString()}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Fluttertoast.showToast(msg: "Wallet selected: ${response.walletName}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Consultation Payment"),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _openCheckout,
          child: Text(
            "Pay ₹${widget.amount}",
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
