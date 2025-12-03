import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/MyActivityService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/RoleService.dart';

class AllActivity extends StatefulWidget {
  @override
  _MyActivityState createState() => _MyActivityState();
}

class _MyActivityState extends State<AllActivity> {
  DateTime? startDate;
  DateTime? endDate;
  String responseMessage = "";
  bool isLoading = true;
  List<Map<String, dynamic>> itemData = [];

  @override
  void initState() {
    super.initState();
    _initializeCurrentMonthDates();
    loadUserData();
  }
  String? salesPersonCode;
  String? region;
  String? bline;
  String fromDate='';
  String toDate="";
  String? cardCode;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    region = prefs.getString('region') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchAllActivity(cardCode!);

  }
  Future<void> fetchAllActivity(String? cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    String formattedStartDate = DateFormat('yyyy-MM-dd').format(startDate ?? DateTime.now());
    String formattedEndDate = DateFormat('yyyy-MM-dd').format(endDate ?? DateTime.now());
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
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode']?.toString() ?? '';
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter": userReportingcode,
              "startDate": formattedStartDate,
              "endDate": formattedEndDate,
              "slpCode": usercode
            };
            final response = await MyActivityService.selectAll(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          allSalesOpportunities.sort((a, b) {
            DateTime dateA = DateFormat('dd-MM-yyyy').parse(a['ActivityDate']);
            DateTime dateB = DateFormat('dd-MM-yyyy').parse(b['ActivityDate']);
            return dateB.compareTo(dateA); // Descending
          });
          setState(() {
            itemData.clear();
            itemData.addAll(allSalesOpportunities);
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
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
  void _initializeCurrentMonthDates() {
    DateTime now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1); // First day of the month
    endDate = DateTime(now.year, now.month + 1, 0); // Last day of the month
  }
  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }
  Future<void> _selectDateRange(BuildContext context) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
        // Print the updated date range
        print('Selected Range: ${formatDate(startDate)} to ${formatDate(endDate)}');
      });

      // Fetch the data with the updated date range
      loadUserData();
      ();
    }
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
            GestureDetector(
              onTap: () => _selectDateRange(context),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4, spreadRadius: 1),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${formatDate(startDate)} to ${formatDate(endDate)}',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(Icons.calendar_month_outlined, color: Color(0xFFB40028)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20), // Space between the date picker and the dropdown

            itemData.isEmpty && !isLoading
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
                itemCount: itemData.length,
                itemBuilder: (context, index) {
                  var item = itemData[index];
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
