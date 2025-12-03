import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leister_app/Product/Product.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ProductService.dart';

class PriceProductView extends StatefulWidget {
  final String itemCode;
  final String itemName;

  PriceProductView({required this.itemCode, required this.itemName});

  @override
  _PriceProductViewState createState() => _PriceProductViewState();
}

class _PriceProductViewState extends State<PriceProductView> {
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

    selectData( cardCode);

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
      final response =await ProductService.selectProductPriceList( cardCode);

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

      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filterpriceproductData = priceproductData.where((report) {
        final searchQuery = normalize(query);

        final PriceListName = normalize(report['PriceListName']?.toString() ?? '');

        return PriceListName.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  @override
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
    body:  Column(
          children: [
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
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
                    hintText: 'Search Name',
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
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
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
            filterpriceproductData.isEmpty && !isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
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
                ? Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xffB40028),
                ),
              ),
            )
                : Expanded(
              child: ListView.builder(
                itemCount: filterpriceproductData.length,  // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = filterpriceproductData[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
                  var priceListName = item['PriceListName'] ?? 'N/A';
                  var price = double.tryParse(item['Price']?.toString() ?? '0.00')
                      ?.toStringAsFixed(2) ??
                      '0.00';
                  return  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 0, 15, 5),
                    child:
                    Card(
                      child: Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            alignment: Alignment.center,
                            backgroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            // Handle button press if needed
                          },
                          child:
                          Row(
                            children: <Widget>[
                              SizedBox(width: 28), // You can use SizedBox for spacing
                              Expanded(
                                child: Text(
                                  priceListName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.normal,
                                    fontSize: 15,
                                    color: Colors.black,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: FaIcon(
                                      FontAwesomeIcons.rupeeSign,
                                      size: 18,
                                      color: Color(0xffB40028),
                                    ),
                                    onPressed: () {},
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(right: 30),
                                    child: Text(
                                      price,
                                      style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 15,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  )

                                ],
                              ),
                            ],
                          ),



                        ),
                      ),
                    ),

                  );
                },
              ),
            ),
          ],
        )
    );
  }
}
