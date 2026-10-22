
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'cart_product.dart';

class ViewProductsPage extends StatefulWidget {
  final String? storeId;
  const ViewProductsPage({super.key, this.storeId});

  @override
  State<ViewProductsPage> createState() => _ViewProductsPageState();
}

class _ViewProductsPageState extends State<ViewProductsPage> {
  List<String> id_ = [];
  List<String> productName_ = [];
  List<String> description_ = [];
  List<String> category_ = [];
  List<String> price_ = [];
  List<String> stock_ = [];
  List<String> image_ = [];

  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts({String search = ''}) async {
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

      var body = {'search': search};

      if (widget.storeId != null) {
        body['store_id'] = widget.storeId!;
      }

      var response =
      await http.post(Uri.parse('$urls/user_view_products/'), body: body);
      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        List<String> id = [];
        List<String> productName = [];
        List<String> description = [];
        List<String> category = [];
        List<String> price = [];
        List<String> stock = [];
        List<String> image = [];

        var arr = jsondata["data"];
        for (var p in arr) {
          id.add(p['id'].toString());
          productName.add(p['product_name'].toString());
          description.add(p['description'].toString());
          category.add(p['category'].toString());
          price.add(p['price'].toString());
          stock.add(p['stock'].toString());
          image.add(p['image'].toString().startsWith('http')
              ? p['image'].toString()
              : urls + p['image'].toString());
        }

        setState(() {
          id_ = id;
          productName_ = productName;
          description_ = description;
          category_ = category;
          price_ = price;
          stock_ = stock;
          image_ = image;
          isLoading = false;
        });
      } else {
        Fluttertoast.showToast(msg: "No products found");
        setState(() {
          id_.clear();
          productName_.clear();
          description_.clear();
          category_.clear();
          price_.clear();
          stock_.clear();
          image_.clear();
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

  void performSearch() async {
    await fetchProducts(search: searchController.text.trim().toLowerCase());
  }

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');
      String? userId = sh.getString('lid');

      if (urls == null || urls.isEmpty) {
        Fluttertoast.showToast(msg: "Server URL not found!");
        return;
      }

      if (userId == null || userId.isEmpty) {
        Fluttertoast.showToast(msg: "User not logged in!");
        return;
      }

      var body = {
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity.toString()
      };

      var response =
      await http.post(Uri.parse('$urls/user_add_to_cart/'), body: body);
      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: jsondata['message'],
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ViewCartPage()),
        );
      } else {
        Fluttertoast.showToast(
            msg: jsondata['message'] ?? "Failed to add to cart");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
    }
  }

  Future<void> showRatingsDialog(String productId, String productName) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? urls = sh.getString('url');

      if (urls == null || urls.isEmpty) {
        Fluttertoast.showToast(msg: "Server URL not found!");
        return;
      }

      var response = await http.post(
        Uri.parse('$urls/view_product_ratings/'),
        body: {'product_id': productId},
      );

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List ratings = jsonData['ratings'];
        double avgRating = jsonData['average_rating'] ?? 0.0;

        showDialog(
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    Color(0xFFF5F5F5),
                  ],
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
                          productName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 18, 82, 98),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFA726).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          avgRating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFA726),
                          ),
                        ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(
                                5,
                                    (index) => Icon(
                                  index < avgRating.floor()
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: Color(0xFFFFA726),
                                  size: 20,
                                ),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "${ratings.length} reviews",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    width: double.maxFinite,
                    child: ratings.isEmpty
                        ? Center(
                      child: Text(
                        "No ratings yet",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    )
                        : ListView.builder(
                      shrinkWrap: true,
                      itemCount: ratings.length,
                      itemBuilder: (context, index) {
                        var r = ratings[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 8),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                      Color.fromARGB(255, 18, 82, 98),
                                      radius: 16,
                                      child: Text(
                                        r['user_name'][0]
                                            .toString()
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r['user_name'],
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              ...List.generate(
                                                5,
                                                    (i) => Icon(
                                                  i < (double.tryParse(r['rating'].toString()) ?? 0).round()  // ✅ FIXED LINE
                                                      ? Icons.star
                                                      : Icons.star_border,
                                                  color: Color(0xFFFFA726),
                                                  size: 14,
                                                ),
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                r['date'] ?? "",
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (r['review'] != null &&
                                    r['review'].toString().isNotEmpty) ...[
                                  SizedBox(height: 8),
                                  Text(
                                    r['review'],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 18, 82, 98),
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text("Close"),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        Fluttertoast.showToast(msg: jsonData['message'] ?? "No ratings found");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching ratings: $e");
    }
  }

  Widget buildProductCard(int index) {
    int quantity = 1;

    return StatefulBuilder(
      builder: (context, setStateCard) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 3,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[100],
                    child: Image.network(
                      image_[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported,
                                size: 50, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              "Image not available",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                        productName_[index],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 18, 82, 98),
                        ),
                      ),
                      SizedBox(height: 4),

                      // Category Badge
                      Container(
                        padding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(0xFF42A5F5).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          category_[index],
                          style: TextStyle(
                            color: Color(0xFF42A5F5),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      SizedBox(height: 12),

                      // Description
                      Text(
                        description_[index],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 16),

                      // Price and Stock Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Price",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                "₹${price_[index]}",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF66BB6A),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: int.parse(stock_[index]) > 0
                                  ? Color(0xFF66BB6A).withOpacity(0.1)
                                  : Color(0xFFEF5350).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  int.parse(stock_[index]) > 0
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  size: 16,
                                  color: int.parse(stock_[index]) > 0
                                      ? Color(0xFF66BB6A)
                                      : Color(0xFFEF5350),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  int.parse(stock_[index]) > 0
                                      ? "In Stock (${stock_[index]})"
                                      : "Out of Stock",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: int.parse(stock_[index]) > 0
                                        ? Color(0xFF66BB6A)
                                        : Color(0xFFEF5350),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Quantity Selector
                      Row(
                        children: [
                          Text(
                            "Quantity:",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove, size: 18),
                                  onPressed: () {
                                    setStateCard(() {
                                      if (quantity > 1) quantity--;
                                    });
                                  },
                                  color: Color.fromARGB(255, 18, 82, 98),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    quantity.toString(),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add, size: 18),
                                  onPressed: () {
                                    setStateCard(() {
                                      quantity++;
                                    });
                                  },
                                  color: Color.fromARGB(255, 18, 82, 98),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await addToCart(id_[index], quantity: quantity);
                              },
                              icon: Icon(Icons.add_shopping_cart_rounded,
                                  size: 20),
                              label: Text("Add to Cart"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                Color.fromARGB(255, 18, 82, 98),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await showRatingsDialog(
                                    id_[index], productName_[index]);
                              },
                              icon: Icon(Icons.star_rounded, size: 18),
                              label: Text("Rating"),
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                Color.fromARGB(255, 18, 82, 98),
                                side: BorderSide(
                                  color: Color.fromARGB(255, 18, 82, 98),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Products",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Color.fromARGB(255, 18, 82, 98),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: "Search products...",
                        prefixIcon: Icon(Icons.search,
                            color: Color.fromARGB(255, 18, 82, 98)),
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      onSubmitted: (value) => performSearch(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: performSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 18, 82, 98),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Icon(Icons.search),
                ),
              ],
            ),
          ),

          // Products List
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
                      Icons.shopping_bag_outlined,
                      size: 80,
                      color: Color.fromARGB(255, 18, 82, 98)
                          .withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    "No Products Found",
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
                      "Try adjusting your search or browse all products",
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
              onRefresh: () => fetchProducts(),
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: id_.length,
                itemBuilder: (context, index) {
                  return buildProductCard(index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
