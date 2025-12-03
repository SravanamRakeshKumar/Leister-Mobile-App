import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leister_app/Product/Product.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ProductService.dart';

class StockProductView extends StatefulWidget {
  final String itemCode;
  final String itemName;

  StockProductView({required this.itemCode, required this.itemName});

  @override
  _StockProductViewState createState() => _StockProductViewState();
}

class _StockProductViewState extends State<StockProductView> {
  String? sessionId;
  String responseMessage = "";
  String cardCode = '';
  String cardName = '';
  bool isLoading = true;
  List<Map<String, dynamic>> priceproductData = [];
  List<Map<String, dynamic>> filterpriceproductData = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cardCode = widget.itemCode;
    cardName = widget.itemName;
    getSessionId();
  }

  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    sessionId = prefs.getString('sessionId');
    // if (sessionId != null && sessionId!.isNotEmpty) {
    selectData(cardCode);
    // }
    // else {
    //   setState(() {
    //     responseMessage = "Session ID is not available";
    //     isLoading = false;
    //   });
    // }
  }

  Future<void> selectData( String cardCode) async {
    // if (sessionId == null || sessionId.isEmpty) {
    //   setState(() {
    //     responseMessage = "Session ID is not available";
    //     isLoading = false;
    //   });
    //   return;
    // }
    setState(() {
      isLoading = true;
    });

    try {
      final response =await ProductService.selectProductStockList(cardCode);

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody.containsKey('value') &&
            responseBody['value'] is List) {
          setState(() {
            priceproductData = List<Map<String, dynamic>>.from(responseBody['value']);
            filterpriceproductData = priceproductData;
          });
        } else {
          setState(() {
            responseMessage = 'No valid data found.';
          });
        }
      } else {
        setState(() {
          responseMessage = 'Failed to retrieve data: ${response.statusCode}';
        });
      }
    } catch (error) {
      setState(() {
        responseMessage = 'Error occurred: $error';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filterpriceproductData = priceproductData;
      });
      return;
    }
    setState(() {
      // filterpriceproductData = priceproductData.where((report) {
      //   final itemName = report['WhsName']?.toString().toLowerCase() ?? '';
      //   final itemCode = report['WhsCode']?.toString().toLowerCase() ?? '';
      //   return itemName.contains(query.toLowerCase()) ||
      //       itemCode.contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filterpriceproductData = priceproductData.where((report) {
        final searchQuery = normalize(query);

        final WhsName = normalize(report['WhsName']?.toString() ?? '');
        final WhsCode = normalize(report['WhsCode']?.toString() ?? '');

        return WhsName.contains(searchQuery)||WhsCode.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  @override
  Widget build(BuildContext context) {
    return
      // WillPopScope(
      // onWillPop: () async {
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(builder: (context) => DashboardScreen()),
      //   );
      //   return false;
      // },
      // child:
      Scaffold(
        backgroundColor: const Color(0xffF0F1F5),
    body: Column(
          children: [
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              child: SizedBox(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    filterSearchResults(value);
                  },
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
                      icon: Icon(Icons.cancel,color: Color(0xffB40028)),
                      onPressed: clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search,color: Color(0xffB40028)),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
              child: Container(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 4, // Adjust the elevation value (default is 2.0)
                    padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: Color(0xffB40028), // Set the border color
                        width: 2, // Set the border width
                      ),
                    ),
                  ),
                  onPressed: () {},
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Expanded( // Ensure text expands to occupy the row space
                        child: Text(
                          "$cardName ($cardCode)",
                          textAlign: TextAlign.center, // Center the text
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Color(0xffB40028),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 15,),
            Expanded(
              child: filterpriceproductData.isEmpty && !isLoading
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 150.0),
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
                  : isLoading
                  ? Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: CircularProgressIndicator(
                    color: Color(0xffB40028),
                  ),
                ),
              )
                  : ListView.builder(
                itemCount: filterpriceproductData.length,
                itemBuilder: (context, index) {
                  var item = filterpriceproductData[index];
                  var Commited = (item['Commited'] ?? 0).toString();
                  var WhsCode = item['WhsCode'] ?? 'null';
                  var WhsName = item['WhsName'] ?? 'null';
                  var Stock = (item['Stock'] ?? 0).toString();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(15, 0, 15, 5),
                    child: Card(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          alignment: Alignment.center,
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {},
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Warehouse Row
                            Row(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(left: 28),
                                  child: SizedBox(
                                    width: 220,
                                    child: Text(
                                      WhsName,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    WhsCode,
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Divider(
                              color: Color(0xffE7E9EE),
                              thickness: 2,
                              height: 0,
                            ),
                            // Stock and Committed
                            Row(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(82, 3, 0, 0),
                                  child: SizedBox(
                                    width: 190,
                                    child: Text(
                                      Stock,
                                      style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 15,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    Commited,
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 15,
                                      color: Colors.black,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            // Labels
                            Row(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(left: 35),
                                  child: SizedBox(
                                    width: 190,
                                    child: Text(
                                      'In Stock',
                                      style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 15,
                                        color: Color(0xffADADAD),
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Committed',
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 14,
                                      color: Color(0xffADADAD),
                                      fontFamily: 'Poppins',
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
                },
              ),
            )

          ],
        )
    );
  }
}
