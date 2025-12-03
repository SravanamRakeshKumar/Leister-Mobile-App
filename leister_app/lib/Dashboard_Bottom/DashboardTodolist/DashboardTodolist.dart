import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/DashboardSalesOpportunityService.dart';
import 'package:leister_app/DBServices/DashboardTodoListService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardAddActivity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'dart:async';
class DashboardTodoList extends StatefulWidget {
  @override
  _DashboardTodoListState createState() => _DashboardTodoListState();
}
class _DashboardTodoListState extends State<DashboardTodoList> {
  String? selectedUser;
  String? costCenterUser;
  String responseMessage = "";
  String? leadDate;
  String? endDate;
  String? cardCode;
  DateTime? soleadDate;
  DateTime? soEndDate;
  String? salesPersonCodefetchNotifications;
  String sent ="sent";

  Future<void> _initializeCurrentMonthDates() async {
    DateTime now = DateTime.now();
    soleadDate = DateTime(now.year, now.month, 1); // Start of current month
    soEndDate = now;
    print('--------soleadDate----${soleadDate}');
    print('--------soEndDate----${soEndDate}');// Current date
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    selectedUser = prefs.getString('selectedUser') ?? '';
    costCenterUser = prefs.getString('costCenterUser') ?? '';
    salesPersonCodefetchNotifications = prefs.getString('salesPersonCodefetchNotifications') ?? '';

    print('-----outsalesPersonCodefetchNotifications----${salesPersonCodefetchNotifications}');
    print('-----selectedcostCenterUser----${costCenterUser}');
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    if (costCenterUser == "ALL") {
      await selectData();
    }else {
      await fetchSigleData();
    }
  }

  Future<void> selectData() async {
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
      setState(() => countloading = true);
      final response = await RoleService.selectRole(cardCode!);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            
            final response = await DashboardTodoListService.selectTodoListData(userReportingcode,sent);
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
            final String currentCardCode = item['createdAt']?.toString() ?? '';
            if (!uniqueCardCodes.contains(currentCardCode)) {
              uniqueCardCodes.add(currentCardCode);
              return true;
            }
            return false;
          }).toList();
          setState(() {
            TodoListData.clear();
            TodoListData.addAll(uniqueSalesOpportunities);
            TodoListData.sort((a, b) {
              DateTime dateA = DateTime.tryParse(a['createdAt'].toString()) ?? DateTime(0);
              DateTime dateB = DateTime.tryParse(b['createdAt'].toString()) ?? DateTime(0);
              return dateB.compareTo(dateA); // latest first
            });

            _filteredTodoListData = List.from(TodoListData);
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
  Future<void> fetchSigleData() async {
    setState(() {
      countloading = true;
    });

    try {
      final response = await DashboardTodoListService.selectTodoListData(costCenterUser!, sent);

      // if (response.statusCode == 200) {
      //   var responseBody = jsonDecode(response.body);
      //
      //   List<Map<String, dynamic>> allData =
      //   List<Map<String, dynamic>>.from(responseBody);
      //
      //   setState(() {
      //     TodoListData = allData;
      //     TodoListData.sort((a, b) {
      //       DateTime dateA = DateTime.tryParse(a['createdAt'].toString()) ?? DateTime(0);
      //       DateTime dateB = DateTime.tryParse(b['createdAt'].toString()) ?? DateTime(0);
      //       return dateB.compareTo(dateA); // latest first
      //     });
      //
      //     _filteredTodoListData = List<Map<String, dynamic>>.from(allData);
      //   });
      // }
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);

        // Parse the response body into a list of maps
        List<Map<String, dynamic>> allData = List<Map<String, dynamic>>.from(responseBody);

        // Filter data based on some condition (example: remove duplicates by CardCode)
        List<Map<String, dynamic>> filteredData = [];
        Set<String> seenCardCodes = {};

        for (var item in allData) {
          final String currentCardCode = item['createdAt']?.toString() ?? '';
          if (!seenCardCodes.contains(currentCardCode)) {
            seenCardCodes.add(currentCardCode);
            filteredData.add(item);
          }
        }

        setState(() {
          TodoListData = filteredData;
          _filteredTodoListData = List<Map<String, dynamic>>.from(filteredData);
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



  List<Map<String, dynamic>>  TodoListData = [];
  List<Map<String, dynamic>> _filteredTodoListData = [];
  final String SalesOpportunitiesId = "";
  bool countloading = false;
  // bool countloading = false;

  TextEditingController _searchController = TextEditingController();
  String category="";
  List<Map<String,dynamic>> CardData = [

  ];
  final List<Map<String,dynamic>> horizontalCardData = [
    { 'status' :'Unread','total' :'','notifyStatus' :"unread"},
    { 'status':'Read','total' :'','notifyStatus':'read'},


  ];
  String selectStatus="unread";



  // void filterSearchResults(String query) {
  //   if (query.isEmpty) {
  //     setState(() {
  //       _filteredTodoListData = TodoListData;
  //     });
  //     return;
  //   }
  //
  //   // setState(() {
  //   //   _filteredTodoListData = TodoListData.where((product) {
  //   //     final createdAt = product['createdAt']?.toString() ?? '';
  //   //     if (createdAt.isEmpty) return false;
  //   //
  //   //     try {
  //   //       // Parse the original format (yyyy-MM-dd HH:mm:ss)
  //   //       final parsedDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(createdAt);
  //   //
  //   //       // Convert to dd-MM-yyyy
  //   //       final formattedDate = DateFormat("dd-MM-yyyy").format(parsedDate);
  //   //
  //   //       // Compare with query (case-insensitive)
  //   //       return formattedDate.contains(query.toLowerCase());
  //   //     } catch (e) {
  //   //       return false;
  //   //     }
  //   //   }).toList();
  //   // });
  //   setState(() {
  //     // filteredOutstanding = Outstanding.where((report) {
  //     //   return (report['CardName'] as String).toLowerCase().contains(query.toLowerCase());
  //     // }).toList();
  //     String normalize(String value) =>
  //         value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
  //
  //     _filteredTodoListData = TodoListData..where((report) {
  //       final searchQuery = normalize(query);
  //
  //       final CustomerCode = normalize(report['leadNumber']?.toString() ?? '');
  //
  //       return CustomerCode.contains(searchQuery);
  //     }).toList();
  //   });
  // }
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredTodoListData = TodoListData;
      });
      return;
    }
    setState(() {
      // filteredOutstanding = Outstanding.where((report) {
      //   return (report['CardName'] as String).toLowerCase().contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredTodoListData = TodoListData.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['leadNumber']?.toString() ?? '');

        return CustomerCode.contains(searchQuery);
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
  String _responseMessage = '';
  String status="read";
  Future<void> handleUpdateNotification(id,notificationStatus) async {
    try {

      final data = {
        "id": id,
        "notificationStatus":status ,

      };
      print('-------data-----${data}');
      final response = await DashboardTodoListService.updateNotification(id,notificationStatus,data);
      if (response.statusCode == 200) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardTodoList(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
      }
      else {
        setState(() {
          _responseMessage = jsonDecode(response.body)['message'];
        });
        showAlert(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: $error";
      });
    }
  }
  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Notification status updated successfully!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DashboardTodoList(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );// Navigate back to RaiseTicket and remove previous routes
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color: Colors.black ,
                  fontSize: 15,// Customize Ok button text color
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  void showAlert(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
        return false;
      },
      child: Scaffold(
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
                        hintText: 'Search Lead No',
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
            SizedBox(height: 20,),
            _filteredTodoListData.isEmpty && !countloading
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
                itemCount: _filteredTodoListData.length,  // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = _filteredTodoListData[index];
                  // print('-----_filteredTodoListData.length,----${_filteredTodoListData}');// Accessing the 'value' list inside the first element of _filteredTodoListData
                  var leadNumber = item['leadNumber']?.toString() ?? "null";
                  var bpName = item['bpName']?.toString() ?? "null";
                  var acceptedRemarks = item['acceptedRemarks']?.toString() ?? "null";
                  var status = item['status']?.toString() ?? "null";
                  var acceptedDate = item['acceptedDate']?.toString() ?? 'null';

                  if (acceptedDate != 'null') {
                    try {
                      DateTime parsedDate = DateFormat("yyyy-MM-dd").parse(acceptedDate);
                      acceptedDate = DateFormat("dd-MM-yyyy").format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }

                  var leadDate = item['createdAt']?.toString() ?? 'null';
                  if (leadDate != 'null') {
                    try {
                      DateTime parsedDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(leadDate);
                      leadDate = DateFormat("dd-MM-yyyy").format(parsedDate);
                    } catch (e) {
                      print("Error formatting date: $e");
                    }
                  }
                  var product = (item['product']?.toString() ?? 'null');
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
                                    margin: const EdgeInsets.fromLTRB(23.0,0, 0,0),
                          child: Text("$leadNumber",
                                      style: TextStyle(color: Color(0xffB40028), fontSize: 16, fontWeight: FontWeight.bold,),
                                    ),
                                  ),
                                  ),

                                ],
                              ),
                              Column(
                                children: [
                                  Divider(color: Color(0xffE7E9EE), thickness: 2,height: 16, ),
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
                                              Text(leadDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Lead Date",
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
                                                product,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Prduct",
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
                                                acceptedDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Follow -Date",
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
                                                bpName,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Lead Name",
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

                                          // Status
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                acceptedRemarks,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Remarks",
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
  }}
