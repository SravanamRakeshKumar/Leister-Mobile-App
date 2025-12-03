import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunitiesView.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/SalesOpportunityAllService.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';

class SalesOpportunities extends StatefulWidget {
  @override
  _SalesOpportunitiesState createState() => _SalesOpportunitiesState();
}
class _SalesOpportunitiesState extends State<SalesOpportunities> {
  final Color activeColor = Color(0xFFB40028);
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  DateTime? startDate;
  DateTime? endDate;
  String responseMessage = "";
  Color _getSeasonColor(String season) {
    switch (season) {
      case 'hot':
        return Color(0xffD40028);
      case 'warm':
        return Color(0xffF8A435);
      case 'cold':
        return Color(0xff73F4EE);
      default:
        return Colors.grey;
    }
  }
  String? salesPersonCode;
  String? cardCode;
  @override
  void initState() {
    super.initState();
    _initializeCurrentMonthDates();
  }
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchData(cardCode!);

  }
  Future<void> fetchData(String cardCode) async {
    await fetchUserHWC(cardCode);
  }

  List<Map<String, dynamic>>  SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  final String SalesOpportunitiesId = "";
  // bool countloading = false;
  bool countloading = false;

  TextEditingController _searchController = TextEditingController();
  String category="";
  Future<void> fetchSalesOpportunity(String cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }
    try {
      String formattedStartDate = DateFormat('yyyy-MM-dd').format(startDate ?? DateTime.now());
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(endDate ?? DateTime.now());
      setState(() => countloading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
    final data = {
                  "costCenter": userReportingcode,
                  "startDate": formattedStartDate,
                  "endDate": formattedEndDate,
                  "slpCode": usercode,
                  "category": category,
                };
    // print('------data-----${data}');
    final response = await SalesOpportunityAllService.selectAllSalesOpportunity(data);
    if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          Set<String> uniqueCardCodes = {};
          List<Map<String, dynamic>> uniqueSalesOpportunities = allSalesOpportunities.where((item) {
            final String currentCardCode = item['cardCode']?.toString() ?? '';
            if (!uniqueCardCodes.contains(currentCardCode)) {
              uniqueCardCodes.add(currentCardCode);
              return true;
            }
            return false;
          }).toList();

          setState(() {
            SalesOpportunitiesData.clear();
            SalesOpportunitiesData.addAll(allSalesOpportunities); // Updated to use uniqueSalesOpportunities
            _filteredReports = List.from(SalesOpportunitiesData);
            countloading = false;
          });
        } else {
          setState(() => countloading = false);
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        countloading = false;
      });
      print("Error: $e");
    }
  }
  Future<void> fetchUserHWC(String cardcode) async {
    if (cardcode == null || cardcode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }
    try {
      String formattedStartDate = DateFormat('yyyy-MM-dd').format(startDate ?? DateTime.now());
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(endDate ?? DateTime.now());
      setState(() => countloading = true);

      final response = await RoleService.selectRole(cardcode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          int totalHotCount = 0, totalWarmCount = 0, totalColdCount = 0;
          double totalHotValue = 0, totalWarmValue = 0, totalColdValue = 0;
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';

            final data = {
              "costCenter": userReportingcode,
              "startDate": formattedStartDate,
              "endDate": formattedEndDate,
              "slpCode": usercode,
            };
            final response = await SalesOpportunityAllService.selectSalesOpportunityHWC(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> cardData = responseBody.cast<Map<String, dynamic>>();
              if (cardData.isNotEmpty) {
                totalHotCount += int.tryParse(cardData[0]['HotCount']?.toString() ?? '0') ?? 0;
                totalHotValue += double.tryParse(cardData[0]['HotValue']?.toString() ?? '0') ?? 0.0;

                totalWarmCount += int.tryParse(cardData[0]['WarmCount']?.toString() ?? '0') ?? 0;
                totalWarmValue += double.tryParse(cardData[0]['WarmValue']?.toString() ?? '0') ?? 0.0;

                totalColdCount += int.tryParse(cardData[0]['ColdCount']?.toString() ?? '0') ?? 0;
                totalColdValue += double.tryParse(cardData[0]['ColdValue']?.toString() ?? '0') ?? 0.0;
              }
            }
          }).toList();

          await Future.wait(apiCalls);
          setState(() {
            horizontalCardData[0]['title'] = totalHotCount.toString();
            horizontalCardData[0]['total'] = totalHotValue.toStringAsFixed(2);

            horizontalCardData[1]['title'] = totalWarmCount.toString();
            horizontalCardData[1]['total'] = totalWarmValue.toStringAsFixed(2);

            horizontalCardData[2]['title'] = totalColdCount.toString();
            horizontalCardData[2]['total'] = totalColdValue.toStringAsFixed(2);

            countloading = false;

          });
          await fetchSalesOpportunity(cardCode!);

        } else {
          print("No data found.");
          setState(() {
            countloading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        countloading = false;
      });
      print("Error: $e");
    }
  }


  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReports = SalesOpportunitiesData;
      });
      return;
    }
    setState(() {
      // _filteredReports = SalesOpportunitiesData.where((report) {
      //   return (report['CardName'] as String).toLowerCase().contains(query.toLowerCase());
      // }).toList();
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
  //HWC
  List<Map<String,dynamic>> horizontalCardData = [
    {'title': '', 'image': 'assets/image1.png' ,'season' :'hot','total' :'' },
    {'title': '', 'image': 'assets/image2.png' , 'season':'warm','total' :''},
    {'title': '', 'image': 'assets/image3.png' ,'season':'cold','total' :''},
  ];
  List<Map<String,dynamic>> CardData = [];
  String fromDate = "";
  String toDate = "";
  void _initializeCurrentMonthDates() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;

    print('-------------changesDropdown----------$changesDropdown');
    print('-------------startDate----------$endDate');

    if(changesDropdown=="ALL") {
      passDataDate();
    }
    DateTime now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);
    loadUserData();

  }
  void passDataDate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fromDate = prefs.getString('fromDate')??'';
    toDate = prefs.getString('toDate')??'';
    print('----------------- From Date----------${fromDate}');
    print('----------------- To Date----------${toDate}');

    startDate = fromDate != null && fromDate != "null"
        ? DateTime.tryParse(fromDate!)
        : null;
    endDate = toDate != null && toDate != "null"
        ? DateTime.tryParse(toDate!)
        : null;


    print('-------------fromDate----------$startDate');
    print('-------------toDate----------$endDate');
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
final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('changesDropdown', true);
      loadUserData();
      ();
    }
  }
  Future<void> saveFilters(String fromdate, String todate,
      String category) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromdate', fromdate);
    await prefs.setString('todate', todate);
    await prefs.setString('category', category);
  }
  Future<void> saveFiltersSalesOpportunityView(String fromdate, String todate,
      String SalesOpportunitiesId,String bline,String regionName,
      String salesPersonId,String LoginCode,) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromdate', fromdate);
    await prefs.setString('todate', todate);
    await prefs.setString('SalesOpportunitiesId', SalesOpportunitiesId);
    await prefs.setString('bline', bline);
    await prefs.setString('regionName', regionName);
    await prefs.setString('salesPersonId', salesPersonId);
    await prefs.setString('LoginCode', LoginCode);

  }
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
            'Sales Opportunity',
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
                      icon: Icon(Icons.cancel,color: Color(0xffB40028)),
                      onPressed: clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search,color: Color(0xffB40028)),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child:  GestureDetector(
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
      ),
            SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: horizontalCardData.map((data) {
                  return Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: cardColor,
                      elevation: 4,
                      child: Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(15)),
                            ),
                          ),
                          onPressed: () async {
                            final dateFormat = DateFormat('yyyy-MM-dd');

                            final String formattedStartDate =
                            startDate != null ? dateFormat.format(startDate!) : '';
                            final String formattedEndDate =
                            endDate != null ? dateFormat.format(endDate!) : '';

                            final String categoryCode = data['season']?.toLowerCase() ?? '';
                            String category;

                            switch (categoryCode) {
                              case 'hot':
                                category = 'H';
                                break;
                              case 'warm':
                                category = 'W';
                                break;
                              case 'cold':
                                category = 'C';
                                break;
                              default:
                                category = 'Unknown';
                            }

                            await saveFilters(formattedStartDate, formattedEndDate, category);
                            Navigator.pushNamed(context, '/SalesOpportunitiesCountView');
                          },

                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 3),
                              Image.asset(
                                data['image'],
                                height: 30,
                                width: 30,
                                fit: BoxFit.cover,
                              ),
                              SizedBox(height: 5),
                              Text(
                                data['title'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.normal),
                              ),
                              SizedBox(height: 5),
                              Text(
                                (double.tryParse(data['total']?.toString() ?? '0') ?? 0).toStringAsFixed(2),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 5),
                              Text(
                                data['season'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: _getSeasonColor(data['season']),
                                    fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 15),

            _filteredReports.isEmpty && !countloading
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
                : countloading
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
                itemCount: _filteredReports.length,  // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = _filteredReports[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
                  var cardName = item['CardName']?.toString() ?? "null";
                  var SalesOpportunitiesId = item['CardCode']?.toString() ?? "null";
                  var bline = item['Bline']?.toString() ?? "null";
                  var regionName = item['RegionName']?.toString() ?? "null";
                  var salesPersonId = item['SalesPerson']?.toString() ?? "null";
                  var LoginCode = item['LoginCode']?.toString() ?? "null";
                  print('======S.Odatas========${_filteredReports.length}');
                  return  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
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
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Display the cardName and cardCode
                                        Text(
                                          cardName,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          SalesOpportunitiesId,
                                          style: TextStyle(
                                            color: Color(0xffB40028), // Set the circular loading color
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      final dateFormat = DateFormat('yyyy-MM-dd');
                                      final String formattedStartDate =
                                      startDate != null ? dateFormat.format(startDate!) : '';
                                      final String formattedEndDate =
                                      endDate != null ? dateFormat.format(endDate!) : '';
                                      await saveFiltersSalesOpportunityView(formattedStartDate,formattedEndDate,SalesOpportunitiesId, bline, regionName,salesPersonId,LoginCode);
                                      Navigator.pushNamed(context, '/SalesOpportunitiesView');
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(10), // Expand the clickable area
                                      child: Icon(
                                        Icons.arrow_circle_right_outlined,
                                        size: 35,
                                        color: Color(0xffB40028),
                                      ),
                                    ),
                                  ),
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
        ),
      ),
    );
  }}
