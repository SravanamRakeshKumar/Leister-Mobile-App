import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/BusinessPartner/BusinessPartner.dart';
import 'package:leister_app/DBServices/ServiceLayerService/IWAPService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
class IWAPApplication extends StatefulWidget {
  final String code;
  final String name;
  const IWAPApplication({Key? key,
    required this.code,
    required this.name,
  }) : super(key: key);
  @override
  _IWAPApplicationState createState() => _IWAPApplicationState();
}
class _IWAPApplicationState extends State<IWAPApplication> {
  String responseMessage = "";
  List<Map<String, dynamic>> IWAPApplication = [];
  List<dynamic> filteredBP = [];
  bool isLoading = true;
  List<Map<String, dynamic>> filteredIWAPApplication = [];
  String cardCode="";
  String cardname="";
  @override
  void initState() {
    super.initState();
    loadUserData();
    cardCode=widget.code;
    cardname=widget.name;

  }
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fetchAdminData(cardCode);
  }
  Future<void> fetchAdminData(String cardCode) async {
    try {
      final response = await IWAPService.selectApplicationIWAP(cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        List<dynamic> data = responseBody["value"] ?? [];
        List<Map<String, dynamic>> salesData =
        List<Map<String, dynamic>>.from(data);
        if (salesData.isNotEmpty) {
          setState(() {
            IWAPApplication.clear();
            IWAPApplication.addAll(salesData);
            filteredIWAPApplication = List.from(IWAPApplication);
            isLoading = false;
          });
          print('UI Updated: ${IWAPApplication.length} items');
        } else {
          setState(() => isLoading = false);
        }
      } else {
        print('Failed to load iwap industry, status: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching iwap industry: $e');
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
    }
  }

  TextEditingController _searchController = TextEditingController();
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredIWAPApplication = IWAPApplication;
      });
      return;
    }
    setState(() {
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
      filteredIWAPApplication = IWAPApplication.where((report) {
        final searchQuery = normalize(query);
        final level3 = normalize(report['Technology']?.toString() ?? '');
        final level2 = normalize(report['Process']?.toString() ?? '');
        return level3.contains(searchQuery) ||
            level2.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BusinessPartner(
            ),
          ),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        backgroundColor: Color(0xffF0F1F5),
        body: Column(
          children: [
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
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
                    hintText: 'Search Technology or Process',
                    hintStyle: TextStyle(
                      color: Color(0xFF686E72),
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      fontFamily: 'Poppins',
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                      onPressed:
                      clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search, color: Color(0xffB40028)),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 15,
            ),
            filteredIWAPApplication.isEmpty && !isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(
                    top: 150.0), // Add margin at the top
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
                itemCount: filteredIWAPApplication.length,
                itemBuilder: (context, index) {
                  // print('-----IWAP App---${filteredIWAPApplication}');
                  var item = filteredIWAPApplication[
                  index];
                  var level1 =
                      item['Technology']?.toString() ?? "null";
                  var level2 = item['Process'] ?? "null";
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),
                    child: Card(
                      child: Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.fromLTRB(
                                0, 0, 0, 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            // Navigate back to RaiseTicket and remove previous routes
                          },
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(23, 7, 0, 5),
                                      child: Text(
                                        "$cardname ($cardCode)",
                                        style: const TextStyle(
                                          color: Color(0xffB40028),
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(color: Color(0xffE7E9EE), thickness: 2, height: 10),

                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 23.0,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                level1,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Technology",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                level2,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Process",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
        ),
      ),
    );
  }
}
