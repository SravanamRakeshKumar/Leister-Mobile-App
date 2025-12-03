import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/DBServices/StockService.dart';
import 'package:leister_app/StockAudit/StockEventDetails.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:intl/intl.dart';

class Stockevent extends StatefulWidget {
  @override
  _StockeventState createState() => _StockeventState();
}

class _StockeventState extends State<Stockevent> {
  List<Map<String, dynamic>>stock = [];
  List<Map<String, dynamic>>filteredStock = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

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
    cardCode = prefs.getString('CardCode') ?? '';
    fetchStock(cardCode!);
  }
  Future<void> fetchStock(String cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      setState(() => isLoading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          Map<String, Map<String, dynamic>> uniqueExpos = {}; // Map to store unique _id
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter":userReportingcode,
            };
            final response = await StockService.selectAllStock(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              if (responseBody != null && responseBody.isNotEmpty) {
                for (var expo in responseBody) {
                  String expoId = expo['_id']?.toString() ?? '';
                  if (expoId.isNotEmpty) {
                    uniqueExpos[expoId] = expo; // Store only unique _id entries
                  }
                }
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          stock.sort((a, b) {
            DateTime dateA = DateFormat('yyyy-mm-dd').parse(a['startDate']);
            DateTime dateB = DateFormat('yyyy-mm-dd').parse(b['startDate']);
            return dateB.compareTo(dateA); // Descending
          });          setState(() {
            stock = uniqueExpos.values.toList(); // Convert map values back to list
            filteredStock = List.from(stock);
          });
        }
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }


  TextEditingController _searchController = TextEditingController();
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredStock = stock;
      });
      return;
    }
    // setState(() {
    //   // filteredStock = stock.where((report) {
    //   //   return (report['name'] as String).toLowerCase().contains(query.toLowerCase());
    //   // }).toList();
    //
    // });
    setState(() {

      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filteredStock = stock.where((report) {
        final searchQuery = normalize(query);

        final contactPersonName = normalize(report['name']?.toString() ?? '');

        return contactPersonName.contains(searchQuery);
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
            'Stock',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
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
            SizedBox(height: 15,),
            filteredStock.isEmpty && !isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
                child: Text(
                  'No stock available.',
                  style: TextStyle(
                      fontSize: 16, color: Colors.grey, fontFamily: 'Poppins'
                  ),
                ),
              ),
            )
                : isLoading ? Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(child: CircularProgressIndicator(color: Color(0xffB40028),),),) : Expanded(
              child: ListView.builder(padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),
                itemCount: filteredStock.length,
                itemBuilder: (context, index) {
                  final item = filteredStock[index];
                  return Padding(padding: const EdgeInsets.only(bottom: 10.0),
                    child: Card(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),),
                        ),
                        onPressed: () {Navigator.push(context,
                            MaterialPageRoute(
                              builder: (context) => StockEventDetails(
                                stockid: item['_id'],
                                name: item['name'],
                                enddate: item['endDate'],
                                description: item['description'],
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(25.0, 10, 0, 0),
                              child: Text(
                                "${item['name']} (${item['description']})",
                                style: TextStyle(
                                    color: Color(0xffB40028),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            Divider(color: Color(0xffE7E9EE), thickness: 2, height: 10,),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 25.0),
                              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['startDate'], style: TextStyle(color: Colors.black, fontSize: 15),),
                                      Text('Start Date', style: TextStyle(color: Colors.grey, fontSize: 15),),],),
                                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['endDate'], style: TextStyle(color: Colors.black, fontSize: 15),),
                                      Text('End Date', style: TextStyle(color: Colors.grey, fontSize: 15),),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
                          ],
                        ),
                      ),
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
