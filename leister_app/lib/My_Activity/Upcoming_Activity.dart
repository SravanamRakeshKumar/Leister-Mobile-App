import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/MyActivityService.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/RoleService.dart';
class UpcomingActivityScreen extends StatefulWidget {
  @override
  _UpcomingActivityScreenState createState() => _UpcomingActivityScreenState();
}

class _UpcomingActivityScreenState extends State<UpcomingActivityScreen> {
  String? sessionId;
  String responseMessage = "";
  List<Map<String, dynamic>> itemData = [];
  bool isLoading = true;
  @override
  String? salesPersonCode;
  String? region;
  String? bline;
  String fromDate="";
  String toDate="";
  String? cardCode;
  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchUpcomingActivity(cardCode!);
  }
  TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredReports = [];
  String fromdate="";
  String todate="";

  Future<void> fetchUpcomingActivity(String? cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      setState(() {
        isLoading = true;
        itemData = [];
      });
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Future> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode']?.toString() ?? '';
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter": userReportingcode,
              "startDate": fromdate,
              "endDate": todate,
              "slpCode": usercode
            };
            final response = await MyActivityService.selectUpcoming(data);
            if (response.statusCode == 200) {
              try {
                final List<dynamic> responseBody = jsonDecode(response.body);
                final currentDate = DateTime.now();

                final List<Map<String, dynamic>> upcomingActivities = responseBody
                    .where((activity) {
                  try {
                    final activityDate = DateFormat("dd-MM-yyyy").parse(activity['ActivityDate']);
                    return activityDate.isAfter(currentDate);
                  } catch (e) {
                    print("Date parse error for activity: ${activity['ActivityDate']} - $e");
                    return false;
                  }
                })
                    .map((e) => e as Map<String, dynamic>)
                    .toList();

                upcomingActivities.sort((a, b) {
                  final dateA = DateFormat('dd-MM-yyyy').parse(a['ActivityDate']);
                  final dateB = DateFormat('dd-MM-yyyy').parse(b['ActivityDate']);
                  return dateB.compareTo(dateA); // Descending
                });

                setState(() {
                  itemData.addAll(upcomingActivities); // Append instead of overwrite
                  _filteredReports = List.from(itemData);
                });

                print("Total upcoming activities fetched so far: ${itemData.length}");
              } catch (e) {
                print("Error processing response: $e");
              }
            }

          }).toList();

          await Future.wait(apiCalls); // Wait for all API calls

          setState(() {
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReports = itemData;
      });
      return;
    }

    setState(() {
      // _filteredReports = itemData.where((report) {
      //   String customerCode = report['CustomerCode']?.toString() ?? '';
      //   String customerName = report['CustomerName']?.toString() ?? '';
      //
      //   return customerCode.toLowerCase().contains(query.toLowerCase()) ||
      //       customerName.toLowerCase().contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredReports = itemData.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CustomerCode']?.toString() ?? '');
        final CustomerName = normalize(report['CustomerName']?.toString() ?? '');

        return CustomerCode.contains(searchQuery)||CustomerName.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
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
                      icon: Icon(Icons.cancel,color: Color(0xffB40028),),
                      onPressed: clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search,color: Color(0xffB40028),),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            _filteredReports.isEmpty && !isLoading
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
                ? Center(
              child: CircularProgressIndicator(
                color: Color(0xffB40028), // Set the circular loading color
              ),
            )
                : Expanded(
              child: ListView.builder(
                itemCount: _filteredReports.length,
                itemBuilder: (context, index) {
                  print('------upcoming length-----${_filteredReports.length}');

                  var item = _filteredReports[index];
                  var cardName = (item['CustomerName']?.toString() ?? 'null');
                  var cardCode = (item['CustomerCode']?.toString() ?? 'null');
                  var product = (item['Product']?.toString() ?? 'null');
                  var contactPerson = (item['ContactPersonName']?.toString() ?? 'null');
                  var salesPerson = (item['SalesPerson']?.toString() ?? 'null');
                  var activityDate = (item['ActivityDate']?.toString() ?? 'null');
                  var content = (item['Content']?.toString() ?? 'null');

                  return Card(
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heading
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, top: 10.0, right: 16.0),
                          child: Text(
                            "$cardName ($cardCode)",
                            style: TextStyle(
                              color: Color(0xffB40028),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // Divider
                        Divider(color: Colors.grey, thickness: 1),

                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contactPerson,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      "Contact Person",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      salesPerson,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      "Sales Person",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      "Product",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      activityDate,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      "Activity Date",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            content,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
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
