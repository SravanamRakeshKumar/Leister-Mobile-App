import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunities.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/SalesOpportunityAllService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/RoleService.dart';
class SalesOpportunitiesCountView extends StatefulWidget {
  @override
  _SalesOpportunitiesCountViewState createState() => _SalesOpportunitiesCountViewState();
}
class _SalesOpportunitiesCountViewState extends State<SalesOpportunitiesCountView> {
  String cardCode = '';
  String bline = '';
  String salesPersonId = '';
  String? category;
  String? fromdate;
  String? todate;

  @override
  void initState() {
    super.initState();

    loadUserData();
  }

  String? salesPersonCode;
  String? region;

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fromdate = prefs.getString('fromdate') ?? '';
    todate = prefs.getString('todate') ?? '';
    category = prefs.getString('category');
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    print(
        '==========category==============${category}${fromdate}${todate}${changesDropdown}');
    cardCode = prefs.getString('CardCode') ?? '';
    fetchSalesOpportunity(cardCode);
  }

  String city = "";
  String state = "";
  String responseMessage = "";
  bool _isLoading = false;
  List<Map<String, dynamic>> SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  final String SalesOpportunitiesId = "";

  Future<void> fetchSalesOpportunity(String cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        _isLoading = false;
      });
      return;
    }
    try {
      setState(() => _isLoading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ??
                '';
            final data = {
              "costCenter": userReportingcode,
              "startDate": fromdate,
              "endDate": todate,
              "slpCode": usercode,
              "category": category,
            };
            // print('------data-----${data}');
            final response = await SalesOpportunityAllService
                .selectAllSalesOpportunity(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<
                  Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          Set<String> uniqueCardCodes = {};
          List<Map<String,
              dynamic>> uniqueSalesOpportunities = allSalesOpportunities.where((
              item) {
            final String currentCardCode = item['cardCode']?.toString() ?? '';
            if (!uniqueCardCodes.contains(currentCardCode)) {
              uniqueCardCodes.add(currentCardCode);
              return true;
            }
            return false;
          }).toList();
          setState(() {
            SalesOpportunitiesData.clear();
            SalesOpportunitiesData.addAll(allSalesOpportunities);

            // 🔽 Sort descending by OpprId
            SalesOpportunitiesData.sort((a, b) {
              int aId = int.tryParse(a['OpprId'].toString()) ?? 0;
              int bId = int.tryParse(b['OpprId'].toString()) ?? 0;
              return bId.compareTo(aId);
            });

            _filteredReports = List.from(SalesOpportunitiesData);
            _isLoading = false;
          });

        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        _isLoading = false;
      });
      print("Error: $e");
    }
  }

  TextEditingController _searchController = TextEditingController();

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReports = SalesOpportunitiesData;
      });
      return;
    }
    setState(() {
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredReports = SalesOpportunitiesData.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CardCode']?.toString() ?? '');
        final CustomerName = normalize(report['CardName']?.toString() ?? '');

        return CustomerCode.contains(searchQuery)||CustomerName.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  Future<void> saveFilters(String fromDate, String toDate) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromDate', fromDate);
    await prefs.setString('toDate', toDate);
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SalesOpportunities(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Sales Opportunity Count View',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
              icon: Icon(Icons.arrow_back),
              color: Colors.white,
              onPressed: () async {
                String formattedStartDate = (fromdate != null &&
                    fromdate!.isNotEmpty)
                    ? "${DateTime
                    .parse(fromdate!)
                    .year
                    .toString()
                    .padLeft(4, '0')}-"
                    "${DateTime
                    .parse(fromdate!)
                    .month
                    .toString()
                    .padLeft(2, '0')}-"
                    "${DateTime
                    .parse(fromdate!)
                    .day
                    .toString()
                    .padLeft(2, '0')} 00:00:00.000"
                    : "null";

                String formattedEndDate = (todate != null && todate!.isNotEmpty)
                    ? "${DateTime
                    .parse(todate!)
                    .year
                    .toString()
                    .padLeft(4, '0')}-"
                    "${DateTime
                    .parse(todate!)
                    .month
                    .toString()
                    .padLeft(2, '0')}-"
                    "${DateTime
                    .parse(todate!)
                    .day
                    .toString()
                    .padLeft(2, '0')} 00:00:00.000"
                    : "null";
                await saveFilters(formattedStartDate, formattedEndDate);
                Navigator.pushNamed(context, '/SalesOpportunity');
              }
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body:
        Column(
          children: [
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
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
                      icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                      onPressed: clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search, color: Color(0xffB40028)),
                  ),
                ),
              ),
            ),
            SizedBox(height: 15,),
            _filteredReports.isEmpty && !_isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 150.0),
                // Add margin at the top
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
                : _isLoading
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
                itemCount: _filteredReports.length, // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = _filteredReports[index]; // Accessing the 'value' list inside the first element of filteredOutstanding
                  print("_filteredReports-------_filteredReports----------------${_filteredReports}");
                  var contactPersonName = item['ContactPersonName']
                      ?.toString() ?? "null";
                  var industryName = item['IndustryName']?.toString() ?? "null";
                  var application = item['Application']?.toString() ?? "null";
                  var salesPerson = item['SalesName']?.toString() ?? "null";
                  var cardCode = item['CardCode']?.toString() ?? "null";
                  var cardName = item['CardName']?.toString() ?? "null";
                  var status = item['StatusFF']?.toString() ?? "null";
                  var remark = item['Remarks']?.toString() ?? "null";
                  var OpprId = item['OpprId']?.toString() ?? "null";
                  var categoryCode = item['Category']?.toString() ?? "null";
                  var categoryLabel = getCategoryLabel(categoryCode);

                  var assigneddateRaw = item['SalesOpportunityDate'];
                  String assigneddate = 'null';

                  // print("assigneddate Raw: $assigneddateRaw");

                  if (assigneddateRaw != null) {
                    try {
                      int timestamp = int.parse(assigneddateRaw.toString());
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(
                          timestamp);
                      assigneddate =
                          DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var product = (item['Product']?.toString() ?? 'null');
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child: Card(
                      child: Container(

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white, elevation: 0,
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            // Navigate to LoginView and remove previous routes
                          },
                          child:
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.fromLTRB(
                                    25.0, 0, 0, 0),
                                child:
                                Text.rich(
                                  TextSpan(
                                    text: cardName,
                                    // Default style applied here
                                    style: TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                    children: [
                                      TextSpan(
                                        text: ' ($cardCode)',
                                        // Different style for the asterisk
                                        style: TextStyle(
                                          color: Color(0xffB40028),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Divider(
                                color: Color(0xffE7E9EE),
                                thickness: 2, // Thickness of the divider line
                                height: 10, // Set height to 0 for precise control
                              ),

                              SizedBox(height: 5,),
                              Padding(
                                padding: const EdgeInsets.only(
                                    left: 23.0, right: 16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // First Column
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: [
                                          // Contact Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                contactPersonName,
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
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                          // Application
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                application,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Application",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                          // Opportunity Date
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                assigneddate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Opportunity Date",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                categoryLabel,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Category",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                OpprId,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "OpprId",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Second Column
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: [
                                          SizedBox(height: 1),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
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
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                          // Sales Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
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
                                          SizedBox(height: 10),

                                          // Status
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                status,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Status",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                remark,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Remark",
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

  String getCategoryLabel(String? code) {
    switch (code) {
      case 'H':
        return 'Hot';
      case 'C':
        return 'Cold';
      case 'W':
        return 'Warm';
      default:
        return 'Unknown';
    }
  }
}