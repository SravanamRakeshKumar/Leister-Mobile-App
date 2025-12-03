import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ActivityLeadService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityLeadBP/ActivityLeadBPTab.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:flutter/gestures.dart';

class SalesOpportunityActivityTabbar extends StatefulWidget {
  @override
  _SalesOpportunityActivityTabbarState createState() => _SalesOpportunityActivityTabbarState();
}
class _SalesOpportunityActivityTabbarState extends State<SalesOpportunityActivityTabbar> {
  String? selectedUser;
  String? costCenterUser;
  String responseMessage = "";
  String? startDate;
  String? endDate;
  String? cardCode;
  DateTime? activitySoStartDate;
  DateTime? activitySoEndDate;

  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedUser = prefs.getString('selectedUser') ?? '';
    costCenterUser = prefs.getString('costCenterUser') ?? '';
    String? startStr = prefs.getString('activityBpStartDate');
    String? endStr = prefs.getString('activityBpEndDate');

    if (startStr != null && endStr != null) {
      activitySoStartDate = DateTime.parse(startStr);
      activitySoEndDate = DateTime.parse(endStr);
    }
    await prefs.setString('activityBpStartDate', activitySoStartDate!.toIso8601String());
    await prefs.setString('activityBpEndDate', activitySoEndDate!.toIso8601String());
    print('-----endStr---**${startStr}');
    print('-----endStr---**${endStr}');
    print('-----activityStartDate---**${activitySoStartDate}');
    print('-----activitySoEndDate---**${activitySoEndDate}');

    cardCode = prefs.getString('CardCode') ?? '';
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;

    if (costCenterUser == "ALL") {
      print("✅ Condition: CostCenterUser = All → calling fetchMultipleCount(All)");
      await fetchMultipleCount();
    }else {
      print("✅ Condition: Default (Not All) → calling fetchSingleCount()");
      await fetchSingleCount();
    }
  }
  Future<void> _selectDateRange(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime currentDate = now;

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: activitySoStartDate ?? DateTime(now.year, now.month, 1),
        end: activitySoEndDate ?? now,
      ),
      firstDate: DateTime(2000),
      lastDate: currentDate,
      helpText: 'Select a date range',
    );

    if (picked != null) {
      if (picked.end.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot select future dates')),
        );
        return;
      }

      setState(() {
        activitySoStartDate = picked.start;
        activitySoEndDate = picked.end;
      });

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('activityBpStartDate', activitySoStartDate!.toIso8601String());
      await prefs.setString('activityBpEndDate', activitySoEndDate!.toIso8601String());

      loadUserData(); // Load data based on new dates
    }
  }

  Future<void> fetchSingleData() async {
    setState(() {
      countloading = true;
    });

    try {
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate = activitySoStartDate != null ? dateFormat.format(activitySoStartDate!) : "null";
      String formattedEndDate = activitySoEndDate != null ? dateFormat.format(activitySoEndDate!) : "null";
      final data = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": selectedUser,
      };

      final response = await ActivityLeadService.selectActivityLeadSO(data);
      // if (response.statusCode == 200) {
      //   var responseBody = jsonDecode(response.body);
      //   List<Map<String, dynamic>> allData = List<Map<String, dynamic>>.from(responseBody);
      //   List<Map<String, dynamic>> filteredData = allData
      //       .where((item) =>
      //   item['TypeofActivity'] == 'SO' &&
      //       item['ActivityType'] == activity)
      //       .toList();
      //   filteredData.sort((a, b) {
      //     int numA = int.tryParse(a['ActivityNumber'].toString()) ?? 0;
      //     int numB = int.tryParse(b['ActivityNumber'].toString()) ?? 0;
      //     return numB.compareTo(numA); // Descending order
      //   });
      //   setState(() {
      //     ActivityLeadSOData = filteredData;
      //     FilteredReportsActivityLeadSOData = filteredData;
      //   });
      //   print('--------------------SOActivitytabbar-----fetchSingleData$fetchSingleData');
      //
      // }
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        List<Map<String, dynamic>> allData =
        List<Map<String, dynamic>>.from(responseBody);

        // 🔹 Filter by activity
        List<Map<String, dynamic>> filteredData = allData
            .where((item) =>
        item['TypeofActivity'] == 'SO'&&
            item['ActivityType'] == activity)
            .toList();

        Map<String, Map<String, dynamic>> uniqueByActivity = {};
        for (var item in filteredData) {
          String actNum = item['ActivityNumber'].toString();
          uniqueByActivity.putIfAbsent(actNum, () => item);

        }
        List<Map<String, dynamic>> deduplicatedList =
        uniqueByActivity.values.toList();
        deduplicatedList.sort((a, b) {
          int numA = int.tryParse(a['ActivityNumber'].toString()) ?? 0;
          int numB = int.tryParse(b['ActivityNumber'].toString()) ?? 0;
          return numB.compareTo(numA);
        });
        setState(() {
          ActivityLeadSOData = deduplicatedList;
          FilteredReportsActivityLeadSOData = deduplicatedList;
        });

      }
      else {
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
      String formattedStartDate = activitySoStartDate != null ? dateFormat.format(activitySoStartDate!) : "null";
      String formattedEndDate = activitySoEndDate != null ? dateFormat.format(activitySoEndDate!) : "null";
      final data = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": finalSalesPersonCode,
      };
      print('---------datassingle------------${data}');
      final response = await ActivityLeadService.selectActivityLeadSOCount(data);
      if (response.statusCode == 200) {
        final List<dynamic> responseBody = jsonDecode(response.body);
        Map<String, int> activityCounts = {
          "Phone Call": 0,
          "Meeting": 0,
          "Upcoming": 0,
        };
        for (var item in responseBody) {
          if (item['TypeofActivity'] == 'SO') {
            String activityType = item['ActivityType'] ?? '';
            int count = int.tryParse(item['ActivityCount'].toString()) ?? 0;

            if (activityCounts.containsKey(activityType)) {
              activityCounts[activityType] = activityCounts[activityType]! + count;
            }
          }
        }
        setState(() {
          horizontalCardData[0]['title'] = activityCounts['Phone Call'].toString();
          horizontalCardData[1]['title'] = activityCounts['Meeting'].toString();
          horizontalCardData[2]['title'] = activityCounts['Upcoming'].toString();
        });
        await fetchSingleData();
      } else {
        print('Failed to retrieve sales opportunities: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving sales opportunities: $error');
    }
  }
  List<Map<String, dynamic>>  ActivityLeadSOData = [];
  List<Map<String, dynamic>> FilteredReportsActivityLeadSOData = [];
  final String SalesOpportunitiesId = "";
  bool countloading = false;
  // bool countloading = false;
  TextEditingController _searchController = TextEditingController();
  String category="";
  List<Map<String,dynamic>> CardData = [];
  final List<Map<String,dynamic>> horizontalCardData = [
    { 'season' :'Phone Call','total' :'' },
    {'season':'Meeting','total' :''},
    { 'season':'Upcoming','total' :''},

  ];
  String activity = "Phone Call";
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
      String formattedStartDate = activitySoStartDate != null ? dateFormat.format(activitySoStartDate!) : "null";
      String formattedEndDate = activitySoEndDate != null ? dateFormat.format(activitySoEndDate!) : "null";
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
            };
            final response = await ActivityLeadService.selectActivityLeadSO(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              print('--------------------SOActivitytabbar-----fetchMultipleData$fetchSingleData');

              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();
              List<Map<String, dynamic>> filteredBPData = salesData
                  .where((item) =>
              item['TypeofActivity'] == 'SO' &&
                  item['ActivityType'] == activity)
                  .toList();

              if (filteredBPData.isNotEmpty) {
                allSalesOpportunities.addAll(filteredBPData);
              }
            }
          }).toList();

          await Future.wait(apiCalls);

// 🔹 Remove duplicates by ActivityNumber
          Map<String, Map<String, dynamic>> uniqueActivities = {};

          for (var item in allSalesOpportunities) {
            String activityNumber = item['ActivityNumber'].toString();
            uniqueActivities[activityNumber] = item; // overwrites duplicates
          }

          setState(() {
            ActivityLeadSOData.clear();
            ActivityLeadSOData.addAll(uniqueActivities.values);

            // Sort by ActivityNumber (descending)
            ActivityLeadSOData.sort((a, b) {
              int numA = int.tryParse(a['ActivityNumber'].toString()) ?? 0;
              int numB = int.tryParse(b['ActivityNumber'].toString()) ?? 0;
              return numB.compareTo(numA);
            });

            FilteredReportsActivityLeadSOData = List.from(ActivityLeadSOData);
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
      String formattedStartDate = activitySoStartDate != null ? dateFormat.format(activitySoStartDate!) : "null";
      String formattedEndDate = activitySoEndDate != null ? dateFormat.format(activitySoEndDate!) : "null";
      setState(() => countloading = true);
      final response = await RoleService.selectRole(cardCode!);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          Map<String, int> totalOpportunityCount = {
            "Phone Call": 0,
            "Meeting": 0,
            "Upcoming": 0,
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
            print('-------ActivityLeadSOCountAll Data------${requestData}');
            final response = await ActivityLeadService.selectActivityLeadSOCount(requestData);
            if (response.statusCode == 200) {
              final List<dynamic> responseBody = jsonDecode(response.body);
              for (var item in responseBody) {
                if (item['TypeofActivity'] == 'SO') {
                  String activityType = item['ActivityType'] ?? '';
                  int count = int.tryParse(item['ActivityCount']?.toString() ?? '0') ?? 0;

                  if (totalOpportunityCount.containsKey(activityType)) {
                    totalOpportunityCount[activityType] =
                        totalOpportunityCount[activityType]! + count;
                  }
                }
              }
            }
          }).toList();

          await Future.wait(apiCalls);

          setState(() {
            horizontalCardData[0]['title'] = totalOpportunityCount['Phone Call'].toString();
            horizontalCardData[1]['title'] = totalOpportunityCount['Meeting'].toString();
            horizontalCardData[2]['title'] = totalOpportunityCount['Upcoming'].toString();

            countloading = false;
          });
          await fetchMultipleData();
        } else {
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
        FilteredReportsActivityLeadSOData = ActivityLeadSOData;
      });
      return;
    }
    setState(() {
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      FilteredReportsActivityLeadSOData = ActivityLeadSOData.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CustomerCode']?.toString() ?? '');
        final ActivityNumber = normalize(report['CustomerName']?.toString() ?? '');

        return CustomerCode.contains(searchQuery)||ActivityNumber.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }
  final Color activeColor = Color(0xFFB40028);
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  @override
  Widget build(BuildContext context) {
    return
    // WillPopScope(
    //   onWillPop: () async {
    //     Navigator.pushReplacement(
    //       context,
    //       MaterialPageRoute(builder: (context) => DashboardScreen()),
    //     );
    //     return false;
    //   },
    //   child:
      Scaffold(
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
                        hintText: 'Search Name or Code',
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
                          '${formatDate(activitySoStartDate)} to ${formatDate(activitySoEndDate)}',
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: horizontalCardData.map((data) {
                  final isSelected = activity == data['season'];
                  final cardBgColor = isSelected ? Color(0xFFFFCDD2) : cardColor;
                  return Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: cardBgColor,
                      elevation: 10,
                      child: Container(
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
                              activity = data['season'];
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
                              SizedBox(height: 5),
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
                              SizedBox(height: 6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 20,),
            FilteredReportsActivityLeadSOData.isEmpty && !countloading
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
                itemCount: FilteredReportsActivityLeadSOData.length,  // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = FilteredReportsActivityLeadSOData[index];
                  print('-----FilteredReportsActivityLeadSOData.length,----${FilteredReportsActivityLeadSOData.length}');// Accessing the 'value' list inside the first element of filteredOutstanding
                  var contactPersonName = item['ContactPersonName']?.toString() ?? "null";
                  var TypeofActivity = item['TypeofActivity']?.toString() ?? "null";
                  var ActivityType = item['ActivityType']?.toString() ?? "null";
                  var salesPerson = item['SalesPerson']?.toString() ?? "null";
                  var ActivityNumber = item['ActivityNumber']?.toString() ?? "null";
                  var CustomerCode = item['CustomerCode']?.toString() ?? "null";
                  var RemindOn = item['RemindOn']?.toString() ?? "null";
                  var startDate = item['StartDate']?.toString() ?? 'null';
                  var endDate = item['EndDate']?.toString() ?? 'null';
                  var product = (item['Product']?.toString() ?? 'null');
                  var SalesOppNo = (item['SalesOppNo']?.toString().isNotEmpty == true)
                      ? item['SalesOppNo'].toString()
                      : 'null';
                  var CustomerName = (item['CustomerName']?.toString() ?? 'null');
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
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, top:10),
                                child:
                                Row(
                                  children: [
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          children: [

                                            TextSpan(
                                              text:CustomerName, // Normal text (not clickable)
                                              style: const TextStyle(
                                                color: Color(0xffB40028),
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: " ($CustomerCode)", // No // ✅ Only this is clickable
                                              style: const TextStyle(
                                                color: Color(0xffB40028),
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                decoration: TextDecoration.underline,          // ✅ underline
                                                decorationColor: Color(0xffB40028),           // ✅ underline color
                                                decorationThickness: 1.5,                                                 ),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          ActivityLeadBPTab(OutstandingId: CustomerCode, customername: CustomerName),
                                                    ),
                                                  );
                                                },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      margin: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                                      child: Text(
                                        SalesOppNo,
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 3,),

                              Divider(
                                color: Color(0xffE7E9EE),
                                thickness: 2, // Thickness of the divider line
                                height: 10, // Set height to 0 for precise control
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
                                                TypeofActivity,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Type of Activity",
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
                                                RemindOn,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Remind On",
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
                                                ActivityType,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Activity Type",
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
                                          // Call Icon
                                          // Column(
                                          //   crossAxisAlignment: CrossAxisAlignment.end,
                                          //   children: [
                                          //     IconButton(
                                          //       icon: Icon(Icons.add_call, size: 35, color: Colors.green),
                                          //       onPressed: _showContactDialog,
                                          //     ),
                                          //   ],
                                          // ),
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
      // ),
    );
  }}
