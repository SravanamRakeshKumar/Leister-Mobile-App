import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/StockAudit/StockEvent.dart';
import 'package:leister_app/StockAudit/StockEventActivity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DBServices/StockService.dart';

class StockEventDetails extends StatefulWidget {
  final String stockid;
  final String name;
  final String description;
  final String enddate;
  StockEventDetails({required this.stockid, required this.name, required this.description, required this.enddate});

  @override
  _StockEventDetailsState createState() => _StockEventDetailsState();
}

class _StockEventDetailsState extends State<StockEventDetails> {
  List<dynamic> stock = [];
  List<dynamic> filteredStock = [];
  bool isLoading = true;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  String? sessionId;
  String? cardCode;
  String? bline;
  String? region;
  String? salesPersonCode;
  String responseMessage = '';

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Load user data from SharedPreferences
    cardCode = prefs.getString('CardCode') ?? '';
    bline = prefs.getString('bline') ?? '';
    region = prefs.getString('region') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';

    // Check if we have necessary session data to fetch exhibitions
    if (bline!.isNotEmpty &&  salesPersonCode!.isNotEmpty && region!.isNotEmpty ) {
      fetchStock(widget.stockid);
    } else {
      if (mounted) {
        setState(() {
          responseMessage = "Session data is incomplete, please check your credentials.";
          isLoading = false; // Ensure loading stops
        });
      }
    }
  }

  Future<void> fetchStock(String stockid) async {
    try {
      setState(() {
        isLoading = true;
      });

      final response = await StockService.getStockByStockeventid(stockid);
      print('Response status code stock item: ${response.statusCode}');
      print('Response body stock item: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Stock data received: $data');

        List<dynamic> allStockEventItems = [];

        if (data is Map<String, dynamic>) {
          // If response is a single object, extract stockeventitems
          if (data['stockeventitems'] != null) {
            allStockEventItems = List.from(data['stockeventitems']);
          }
        } else if (data is List) {
          // If response is a list of stock events, flatten stockeventitems
          allStockEventItems = data
              .where((stockEvent) => stockEvent['stockeventitems'] != null)
              .expand((stockEvent) => stockEvent['stockeventitems'] as List)
              .toList();
        }

        setState(() {
          stock = allStockEventItems;
          filteredStock = allStockEventItems;
          responseMessage = allStockEventItems.isEmpty ? "No stock items found." : "";
          isLoading = false;
        });
      } else {
        setState(() {
          responseMessage = 'Failed to fetch stock: ${response.statusCode} - ${response.reasonPhrase}';
          isLoading = false;
        });
        print(responseMessage);
      }
    } catch (e) {
      setState(() {
        responseMessage = 'Error fetching stock: $e';
        isLoading = false;
      });
      print(responseMessage);
    }
  }


  void filterStock(String query) {
    // setState(() {
    //   searchQuery = query;
    //   filteredStock = stock
    //       .where((item) =>
    //   item['itemDescription']
    //       .toString()
    //       .toLowerCase()
    //       .contains(query.toLowerCase()) ||
    //       item['itemNo'].toString().contains(query))
    //       .toList();
    // });
    setState(() {

      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filteredStock = stock.where((report) {
        final searchQuery = normalize(query);

        final itemDescription = normalize(report['itemDescription']?.toString() ?? '');
        final itemNo = normalize(report['itemNo']?.toString() ?? '');

        return itemDescription.contains(searchQuery)||itemNo.contains(searchQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => Stockevent(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent default pop
      },

      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Stock Event',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => Stockevent(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: isLoading
            ? Center(child: CircularProgressIndicator(color: Color(0xffB40028)))
            : Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(15.0), child: TextField(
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
                hintText: 'Search Item No or Description',
                hintStyle: TextStyle(
                    color: Color(0xFF686E72),
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins'),
                suffixIcon: Icon(Icons.search, color: Color(0xffB40028)),
              ),
              onChanged: filterStock,
            ),
            ),

            // Name & Description Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: SizedBox(
                width: double.infinity, // Full-width button
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // Button Background
                    side: BorderSide(color: Color(0xffB40028), width: 2), // Red Border
                    padding: EdgeInsets.symmetric(vertical: 12), // Vertical Padding
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {},
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.name,
                        style: TextStyle(fontSize: 18, color: Color(0xffB40028), fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      Text(
                        widget.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Color(0xffB40028)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Stock List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: filteredStock.length,
                itemBuilder: (context, index) {
                  final item = filteredStock[index];

                  return Card(
                    color: Colors.white, // Card background white
                    shape: RoundedRectangleBorder(

                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(15),
                      title: Text(
                        "${item['itemNo']}",
                        style: TextStyle(color: Color(0xffB40028), fontFamily: 'Poppins', fontSize: 15),
                      ),
                      subtitle: Text(
                        "${item['itemDescription']}",
                        style: TextStyle(color: Colors.black, fontFamily: 'Poppins', fontSize: 15),
                      ),
                      trailing: Icon(Icons.arrow_forward, color: Color(0xffB40028)),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => StockEventActivity(
                              itemNo: item['itemNo'].toString(),
                              itemDescription: item['itemDescription'].toString(),
                              enddate: widget.enddate,
                              name: widget.name,
                              description: widget.description,
                              stockid:widget.stockid
                          ),
                        ));
                      },

                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
