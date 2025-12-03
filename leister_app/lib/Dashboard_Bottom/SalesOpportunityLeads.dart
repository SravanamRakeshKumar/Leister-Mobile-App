import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/DashboardSalesOpportunityService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardAddActivity.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesopportunityLeadBPTab.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLeadsInformation&Stages/SalesOpportunityLeadStages.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';

class SalesOpportunityLeads extends StatefulWidget {
  @override
  _SalesOpportunityLeadsState createState() => _SalesOpportunityLeadsState();
}
class _SalesOpportunityLeadsState extends State<SalesOpportunityLeads> {
  String? selectedUser;
  String? costCenterUser;
  String responseMessage = "";
  String? startDate;
  String? endDate;
  String? cardCode;
  DateTime? soStartDate;
  DateTime? soEndDate;

  Future<void> _initializeCurrentMonthDates() async {
    DateTime now = DateTime.now();
    soStartDate = DateTime(now.year, now.month, 1); // Start of current month
    soEndDate = now;
    print('--------soStartDate----${soStartDate}');
    print('--------soEndDate----${soEndDate}');// Current date
  }

  Future<void> _selectDateRange(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime currentDate = now;

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: soStartDate ?? DateTime(now.year, now.month, 1),
        end: soEndDate ?? now,
      ),
      firstDate: DateTime(2000), // Allow selecting from any previous date
      lastDate: currentDate,     // Restrict to today (no future)
      helpText: 'Select a date range',
    );

    if (picked != null) {
      if (picked.end.month == now.month && picked.end.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot select future dates')),
        );
        return;
      }

      setState(() {
        soStartDate = picked.start;
        soEndDate = picked.end;
      });

      loadUserData();
    }
  }
  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedUser = prefs.getString('selectedUser') ?? '';
    selectedUser = prefs.getString('selectedUser') ?? '';

    costCenterUser = prefs.getString('costCenterUser') ?? '';
    startDate = prefs.getString('startDate');
    endDate = prefs.getString('endDate');
    cardCode = prefs.getString('CardCode') ?? '';

    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    print('----------Sales True-------${changesDropdown}');
    print('----------So selectedUser-------${selectedUser}');
    print('----------So selectedUser-------${costCenterUser}');
    if (costCenterUser == "ALL") {
      print("✅ Condition: CostCenterUser = All → calling fetchMultipleCount(All)");
      await fetchMultipleCount();
    }else {
      print("✅ Condition: Default (Not All) → calling fetchSingleCount()");
      await fetchSingleCount();
    }
  }

  Future<void> fetchSingleData() async {
    setState(() {
      countloading = true;
    });
    try {
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate = soStartDate != null ? dateFormat.format(soStartDate!) : "null";
      String formattedEndDate = soEndDate != null ? dateFormat.format(soEndDate!) : "null";
      final data = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": selectedUser,
        "opportunity": opportunity,
      };
      print('--------data${data}');
      final response = await DashboardSalesOpportunityService.selectDashboardSalesOpportunity(data);

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        List<Map<String, dynamic>> responseData = List<Map<String, dynamic>>.from(responseBody);

        // 🔽 Sort by StartDate in descending order
        responseData.sort((a, b) {
          int numA = int.tryParse(a['OppportunityId'].toString()) ?? 0;
          int numB = int.tryParse(b['OppportunityId'].toString()) ?? 0;
          return numB.compareTo(numA); // Descending order
        });
        setState(() {
          SalesOpportunitiesData = responseData;
          _filteredReports = SalesOpportunitiesData;
        });

        print('--------------------SO Leads-----fetchSingleData$_filteredReports');
      } else {
        print('Failed to retrieve myactivity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving myactivity reports: $error');
    } finally {
      setState(() {
        countloading = false;
      });
    }
  }

  Future<void> fetchSingleCount() async {
    try {
      String finalSalesPersonCode = selectedUser?.isNotEmpty == true ? selectedUser! : '';
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate = soStartDate != null ? dateFormat.format(soStartDate!) : "null";
      String formattedEndDate = soEndDate != null ? dateFormat.format(soEndDate!) : "null";
      final data = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": finalSalesPersonCode,
      };
      print('---------datassingle------------${data}');
      final response = await DashboardSalesOpportunityService.selectDashboardSalesOpportunityCount(data);
      print('--- API Response: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> responseBody = jsonDecode(response.body);
        Map<String, int> opportunityCounts = {
          "Open": 0,
          "Expired": 0,
          "Won": 0,
          "Lost": 0,
        };

        for (var item in responseBody) {
          String type = item['TypeofOpportunity'] ?? '';
          int count = int.tryParse(item['OpportunityCount'].toString()) ?? 0;

          if (opportunityCounts.containsKey(type)) {
            opportunityCounts[type] = opportunityCounts[type]! + count;
          }
        }

        setState(() {
          horizontalCardData[0]['title'] = opportunityCounts['Open'].toString();
          horizontalCardData[1]['title'] = opportunityCounts['Expired'].toString();
          horizontalCardData[2]['title'] = opportunityCounts['Won'].toString();
          horizontalCardData[3]['title'] = opportunityCounts['Lost'].toString();
        });
        await fetchSingleData();


      } else {
        print('Failed to retrieve sales opportunities: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving sales opportunities: $error');
    }
  }
  List<Map<String, dynamic>>  SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  final String SalesOpportunitiesId = "";
  bool countloading = false;
  // bool countloading = false;

  TextEditingController _searchController = TextEditingController();
  String category="";
  List<Map<String,dynamic>> CardData = [

  ];
  final List<Map<String,dynamic>> horizontalCardData = [
    { 'season' :'Open','total' :'' },
    { 'season':'Expired','total' :''},
    {'season':'Won','total' :''},
    {'season':'Lost','total' :''},

  ];
  String opportunity="Open";
  Future<void> fetchMultipleData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardCode = prefs.getString('CardCode'); // Get saved CardCode

    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }
    try {
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate = soStartDate != null ? dateFormat.format(soStartDate!) : "null";
      String formattedEndDate = soEndDate != null ? dateFormat.format(soEndDate!) : "null";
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
              "opportunity":opportunity
            };
            print('------opppostdata-----${data}');
            final response = await DashboardSalesOpportunityService.selectDashboardSalesOpportunity(data);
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
            final String currentCardCode = item['costCenterUser']?.toString() ?? '';
            if (!uniqueCardCodes.contains(currentCardCode)) {
              uniqueCardCodes.add(currentCardCode);
              return true;
            }
            return false;
          }).toList();
          allSalesOpportunities.sort((a, b) {
            int numA = int.tryParse(a['OppportunityId'].toString()) ?? 0;
            int numB = int.tryParse(b['OppportunityId'].toString()) ?? 0;
            return numB.compareTo(numA); // Descending order
          });
          setState(() {
            SalesOpportunitiesData.clear();
            SalesOpportunitiesData.addAll(allSalesOpportunities);

            // 🔽 Sort by StartDate in descending order (epoch timestamp)
            SalesOpportunitiesData.sort((a, b) {
              int startA = a['StartDate'] ?? 0;
              int startB = b['StartDate'] ?? 0;
              return startB.compareTo(startA); // Descending
            });

            _filteredReports = List.from(SalesOpportunitiesData);
            countloading = false;
          });

          print('--------------------SO Leads-----fetchMultipleData$_filteredReports');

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
  Future<void> fetchMultipleCount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardCode = prefs.getString('CardCode'); // Get saved CardCode

    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }
    try {
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate = soStartDate != null ? dateFormat.format(soStartDate!) : "null";
      String formattedEndDate = soEndDate != null ? dateFormat.format(soEndDate!) : "null";
      setState(() => countloading = true);
      final response = await RoleService.selectRole(cardCode!);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          Map<String, int> totalOpportunityCount = {
            'Open': 0,
            'Expired': 0,
            'Won': 0,
            'Lost': 0,
          };

          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';

            final requestData = {
              "costCenter": userReportingcode,
              "startDate": formattedStartDate,
              "endDate": formattedEndDate,
              "slpCode": usercode,
            };
            print('-------datas------${requestData}');
            final response = await DashboardSalesOpportunityService.selectDashboardSalesOpportunityCount(requestData);
            if (response.statusCode == 200) {
              final List<dynamic> responseBody = jsonDecode(response.body);

              for (var item in responseBody) {
                String type = item['TypeofOpportunity'] ?? '';
                int count = int.tryParse(item['OpportunityCount']?.toString() ?? '0') ?? 0;

                if (totalOpportunityCount.containsKey(type)) {
                  totalOpportunityCount[type] = totalOpportunityCount[type]! + count;
                }
              }
            }
          }).toList();

          await Future.wait(apiCalls);

          setState(() {
            horizontalCardData[0]['title'] = totalOpportunityCount['Open'].toString();
            horizontalCardData[1]['title'] = totalOpportunityCount['Expired'].toString();
            horizontalCardData[2]['title'] = totalOpportunityCount['Won'].toString();
            horizontalCardData[3]['title'] = totalOpportunityCount['Lost'].toString();

            countloading = false;
          });
          await fetchMultipleData();

        }

        else {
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
      //   final itemName = report['CardName']?.toString().toLowerCase() ?? '';
      //   final itemCode = report['CardCode']?.toString().toLowerCase() ?? '';
      //
      //   return itemName.contains(query.toLowerCase()) ||
      //       itemCode.contains(query.toLowerCase()) ;
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredReports = SalesOpportunitiesData.where((report) {
        final searchQuery = normalize(query);

        final itemName = normalize(report['CardName']?.toString() ?? '');
        final itemCode = normalize(report['CardCode']?.toString() ?? '');

        return itemName.contains(searchQuery) || itemCode.contains(searchQuery);
      }).toList();

    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }
  Future<void> saveFilters(String fromDate, String toDate,String selectedUser,String costCenterUser ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromDate', fromDate);
    await prefs.setString('toDate', toDate);
    await prefs.setString('selectedUser', selectedUser);
    await prefs.setString('costCenter', costCenterUser);

    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    //
    //
    // // await prefs.setBool('passdata', passdata);
    print('-----save selectedUser---${selectedUser}');
    print('-----save costCenter---${costCenterUser}');
    print('----- ===changesDropdown---====${changesDropdown}');
  }
  final Color activeColor = Color(0xFFB40028);
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  @override
  void initState() {
    super.initState();
    _initializeCurrentMonthDates();
    loadUserData();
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
          backgroundColor: const Color(0xffB40028),
          title: const Text(
            'Opportunity',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );// Navigate to LoginView and remove previous routes
            },
          ),
        ),
        backgroundColor: const Color(0xffF0F1F5),
        body: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return
                    TextField(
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
                          fontFamily: 'Poppins',
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                          onPressed: clearSearch,
                        )
                            : Icon(Icons.search, color: Color(0xffB40028)),
                      ),
                    );
                },
              ),
            ),
            const SizedBox(height:15),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 0,12, 0),
              child:
              GestureDetector(
                onTap: () => _selectDateRange(context),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical:12, horizontal: 20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          spreadRadius: 1),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${formatDate(soStartDate)} to ${formatDate(soEndDate)}',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.calendar_month_outlined,
                          color: activeColor),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),

            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: horizontalCardData.map((data) {
                    final isSelected = opportunity == data['season'];
                    final cardBgColor = isSelected ? Color(0xFFFFCDD2) : cardColor;
                    return Container(
                      width: 75,
                      // height: 100,
                      margin: EdgeInsets.symmetric(horizontal: 6),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        color: cardBgColor,
                        elevation: 4,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cardBgColor,
                            elevation: 0,
                            padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(15)),
                            ),
                          ),
                          onPressed: () async {
                            setState(() {
                              opportunity = data['season'];
                            });
                            if (costCenterUser == "ALL") {
                              print("✅ Condition: CostCenterUser = All → calling fetchMultipleData(All)");
                              await fetchMultipleData();
                            } else {
                              print("✅ Condition: Default (Not All) → calling fetchSingleData()");
                              await fetchSingleData();
                            }
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // SizedBox(height: 3),
                              // Image.asset(
                              //   data['image'],
                              //   height: 40,
                              //   width: 40,
                              //   fit: BoxFit.cover,
                              // ),
                              SizedBox(height: 3),
                              Text(
                                data['title']?.toString() ?? '0',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 3),
                              Text(
                                data['season'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  // color: _getSeasonColor(data['season']),
                                  color: Color(0xffB40028),
                                  fontSize: 15,
                                  // fontWeight: FontWeight.w700
                                ),
                              ),
                              SizedBox(height: 3),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            SizedBox(height: 20,),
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
                  var item = _filteredReports[index];
                  print('-----_filteredReports.length,----${_filteredReports.length}');// Accessing the 'value' list inside the first element of filteredOutstanding
                  var contactPersonName = item['ContactPersonName']?.toString() ?? "null";
                  var industryName = item['Industry']?.toString() ?? "null";
                  var application = item['Application']?.toString() ?? "null";
                  var salesPerson = item['SalesName']?.toString() ?? "null";
                  var cardcode = item['CardCode']?.toString() ?? "null";
                  var cardName = item['CardName']?.toString() ?? "null";
                  var oppportunityId = item['OppportunityId']?.toString() ?? "null";
                  var oppportunityName = item['SalesOpportunityName']?.toString() ?? "null";

                  var startDate = item['StartDate']?.toString() ?? 'null';
                  if (startDate != 'null') {
                    try {
                      int timestamp = int.tryParse(startDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      startDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var endDate = item['EndDate']?.toString() ?? 'null';
                  if (endDate != 'null') {
                    try {
                      int timestamp = int.tryParse(endDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      endDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var product = (item['Product']?.toString() ?? 'null');
                  var remark = (item['Remarks']?.toString() ?? '');
                  var PredDate = item['PredDate']?.toString() ?? '';
                  if (PredDate != 'null') {
                    try {
                      int timestamp = int.tryParse(PredDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      PredDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  return  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child: Card(
                      child: Container(

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,                    elevation: 0,
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                          },
                          child:
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(child:
                                  Container(
                                    margin: const EdgeInsets.fromLTRB(23.0, 0, 0, 0),
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          color: Colors.black, // default text color
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                        children: [
                                          TextSpan(
                                            text: cardName, // normal text
                                            style: const TextStyle(
                                              color: Color(0xffB40028),
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,                                            ),
                                          ),
                                          TextSpan(
                                            text: " ($cardcode)", // clickable text
                                            style: const TextStyle(
                                              color: Color(0xffB40028),
                                              decoration: TextDecoration.underline,
                                              decorationColor: Color(0xffB40028),
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                // 👉 Navigate only when CardCode is clicked
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>  SalesOpportunityLeadBPTab(OutstandingId: cardcode, customername: cardName),
                                                  ),
                                                );
                                              },
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  ),
                                  Container(
                                    margin: const EdgeInsets.fromLTRB(0.0,0, 0,0),
                                    child:
                                    IconButton(icon: Icon(Icons.arrow_circle_right_outlined, size: 20.0,),                  color: Color(0xffB40028),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>DashboardAddActivity(  opportunityId:oppportunityId,opportunityName:oppportunityName,cardcode:cardcode)
                                          ),
                                        );// Navigate to LoginView and remove previous routes
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Divider(color: Color(0xffE7E9EE), thickness: 2,height: 0, ),
                                ],
                              ),
                              SizedBox(height: 5,),
                              Padding(
                                padding: const EdgeInsets.only(left: 23.0, right: 16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Contact Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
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

                                          // Industry
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                oppportunityId,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Oppportunity Id",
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
                                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                startDate,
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
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 1),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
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

                                          // Sales Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                industryName,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Industry",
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
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                endDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "End Date",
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
                              SizedBox(height: 5),
                              if(opportunity=="Open")...[
                                Divider(
                                  color: Color(0xffE7E9EE),
                                  thickness: 2,
                                  height: 0,
                                ),
                                SizedBox(height: 5,),
                                Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        SalesOpportunityLeadsStages(OutstandingId: cardcode, customername: cardName, contactPerson: contactPersonName, product: product, application: application, salesOpportunitystartdate: startDate, salesOpportunityremark: remark, startDate: startDate, contactPersonName: contactPersonName, salespersonName: salesPerson, endDate: endDate, salesOpportunity: oppportunityName, industry: industryName, remarks: remark, opportunityId: oppportunityId,PredDate:PredDate)
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                "Information / Stages",
                                                style: TextStyle(
                                                  color: Color(0xffB40028),
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),


                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                              ],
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
