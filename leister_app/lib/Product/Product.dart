import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Product/ProductDetailsView.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ProductService.dart';

class Product extends StatefulWidget {
  @override
  _ProductState createState() => _ProductState();
}

class _ProductState extends State<Product> {
  final String productId = "";
  String? sessionId;
  String responseMessage = "";
  bool isLoading = true;
  List<Map<String, dynamic>> productData = [];
  List<Map<String, dynamic>> filterProductData = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectData();
  }

  Future<void> selectData() async {
    setState(() {
      isLoading = true;
    });
    try {
      print("Session ID: $sessionId");
      final response = await ProductService.selectProduct();
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody.containsKey('value') &&
            responseBody['value'] is List) {
          await Future.delayed(Duration(seconds: 2));
          setState(() {
            productData = (responseBody['value'] as List)
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            filterProductData = productData;
          });
        } else {
          print('Response does not contain a valid list under "value"');
        }
      } else {
        print('Failed to retrieve products: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving products: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filterProductData = productData;
      });
      return;
    }
    setState(() {
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filterProductData = productData.where((report) {
        final searchQuery = normalize(query);

        final ItemName = normalize(report['ItemName']?.toString() ?? '');
        final ItemCode = normalize(report['ItemCode']?.toString() ?? '');

        return ItemName.contains(searchQuery) || ItemCode.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Navigator.pop(context);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Product',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              // Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );

            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              child: TextField(
                controller: _searchController,
                onChanged: filterSearchResults,
                cursorColor: Color(0xffB40028),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(width: 1.0, color: Colors.white),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 2.0, color: Colors.white),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 2.0, color: Colors.white),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Search Code or Name',
                  hintStyle: TextStyle(
                    color: Color(0xFF686E72),
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins',
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                    onPressed: clearSearch,
                  )
                      : Icon(Icons.search, color: Color(0xffB40028)),
                ),
              ),
            ),
            const SizedBox(height: 15),
            if (filterProductData.isEmpty && !isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 150.0),
                child: Center(
                  child: Text(
                    'No Data',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                ),
              )
            else if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 50),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xffB40028),
                  ),
                ),
              )
            else
              ...filterProductData.map((item) {
                return _buildProductCard(
                  item['ItemName'] ?? 'null',
                  item['ItemCode']?.toString() ?? 'null',
                  context,
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
      String title, String subtitle, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Card(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.fromLTRB(25, 10, 0, 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      ProductDetailsView(itemCode: subtitle, itemName: title)),
              // (Route<dynamic> route) => false,
            );
          },
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(color: Colors.black, fontSize: 15)),
                    Text(subtitle,
                        style: TextStyle(color: Colors.black, fontSize: 15)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ProductDetailsView(
                            itemCode: subtitle, itemName: title)),
                    // (Route<dynamic> route) => false,
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(10),
                  child: const Icon(
                    Icons.arrow_circle_right_outlined,
                    size: 35,
                    color: Color(0xffB40028),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
