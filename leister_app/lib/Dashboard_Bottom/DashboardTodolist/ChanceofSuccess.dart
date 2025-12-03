import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/DashboardTodoListService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardTodolist/DashboardTodolistTabbar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'dart:async';
class ChanceofSuccess extends StatefulWidget {
  @override
  _ChanceofSuccessState createState() => _ChanceofSuccessState();
}
class _ChanceofSuccessState extends State<ChanceofSuccess> {
  String? selectedUser;
  String? costCenterUser;
  String responseMessage = "";
  String? leadDate;
  String? endDate;
  String? cardCode;
  DateTime? soleadDate;
  DateTime? soEndDate;

  Future<void> _initializeCurrentMonthDates() async {
    DateTime now = DateTime.now();
    soleadDate = DateTime(now.year, now.month, 1); // Start of current month
    soEndDate = now;
    print('--------soleadDate----${soleadDate}');
    print('--------soEndDate----${soEndDate}');// Current date
  }

  Future<void> _selectDateRange(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime currentDate = now;

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: soleadDate ?? DateTime(now.year, now.month, 1),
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
        soleadDate = picked.start;
        soEndDate = picked.end;
      });

      loadUserData();
    }
  }
  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }

  String? salesPersonCodefetchNotifications;

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    selectedUser = prefs.getString('selectedUser') ?? '';
    costCenterUser = prefs.getString('costCenterUser') ?? '';
    salesPersonCodefetchNotifications = prefs.getString('salesPersonCodefetchNotifications') ?? '';

    print('-----outsalesPersonCodefetchNotifications----${salesPersonCodefetchNotifications}');
    print('-----selectedcostCenterUser----${costCenterUser}');
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    // if(cardCode==costCenterUser) {
    //   await selectData(costCenterUser!);
    // }
    // else if (changesDropdown == true) {
    //   fetchSigleData();
    // }
    // else {
    //   await selectData(costCenterUser!);
    // }
    if (costCenterUser == "ALL") {
      await fetchMultipleCount();
    }else {
      await fetchSingleCount();
    }
  }
  Future<void> fetchSingleData(costCenterUser, selectedUser, notifyStatus) async {
    setState(() {
      countloading = true;
    });

    try {
      final response = await DashboardTodoListService.selectTodoList(
        costCenterUser,
        selectedUser,
        selectStatus,
      );

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        List<Map<String, dynamic>> todoList = responseBody.cast<Map<String, dynamic>>();

        // 🔽 Sort by leadDate descending


        setState(() {
          TodoListData = todoList;
          TodoListData.sort((a, b) {
            int numA = int.tryParse(a['OppportunityId'].toString()) ?? 0;
            int numB = int.tryParse(b['OppportunityId'].toString()) ?? 0;
            return numB.compareTo(numA); // Descending order
          });
          _filteredTodoListData = todoList;
          print('-------------------------_filteredTodoListData$_filteredTodoListData');
        });

      } else if (response.statusCode == 204) {
        // No content case: just clear the list
        setState(() {
          TodoListData = [];
          _filteredTodoListData = [];
        });
        print('No data available for the selected filters (204 No Content).');

      } else {
        print('Failed to retrieve activity reports: ${response.statusCode}');
      }

    } catch (error) {
      print('Exception occurred while retrieving activity reports: $error');
    }

    finally {
      setState(() {
        countloading = false;
      });
    }
  }

  Future<void> fetchSingleCount() async {
    try {
      for (String status in ['read', 'unread']) {
        final response = await DashboardTodoListService.selectTodoList(costCenterUser!, selectedUser!, status);

        if (response.statusCode == 200) {
          final List<dynamic> responseBody = jsonDecode(response.body);
          setState(() {
            if (status == 'unread') {
              horizontalCardData[0]['title'] = responseBody.length.toString();
            } else if (status == 'read') {
              horizontalCardData[1]['title'] = responseBody.length.toString();
            }
          });
          fetchSingleData(costCenterUser,selectedUser,selectStatus);
        } else if (response.statusCode == 204) {
          setState(() {
            if (status == 'unread') {
              horizontalCardData[0]['title'] = '0';
            } else if (status == 'read') {
              horizontalCardData[1]['title'] = '0';
            }
          });
        } else {
          print('Unexpected status code for $status: ${response.statusCode}');
        }
      }
    } catch (error) {
      print('Exception occurred while retrieving counts: $error');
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
  Future<void> fetchMultipleData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardcode = prefs.getString('CardCode'); // Get from prefs

    if (cardcode == null || cardcode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }
    try {
      setState(() => countloading = true);
      final response = await RoleService.selectRole(
        cardcode == "All" ? "" : cardcode,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];

          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';

            final response = await DashboardTodoListService.selectTodoList(
              userReportingcode,
              usercode,
              selectStatus,
            );

            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();

              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            } else if (response.statusCode == 204) {
              setState(() {
                TodoListData = [];
                _filteredTodoListData = [];
              });
            }
          }).toList();

          await Future.wait(apiCalls);




          setState(() {
            TodoListData.clear();
            TodoListData.addAll(allSalesOpportunities);
            TodoListData.sort((a, b) {
              int numA = int.tryParse(a['opportunityID'].toString()) ?? 0;
              int numB = int.tryParse(b['opportunityID'].toString()) ?? 0;
              return numB.compareTo(numA); // Descending order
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
      print("Error---: $e");
    }
  }


  Future<void> fetchMultipleCount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardcode = prefs.getString('CardCode'); // Get from prefs

    if (cardcode == null || cardcode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        countloading = false;
      });
      return;
    }

    try {
      setState(() => countloading = true);

      final response = await RoleService.selectRole(
        cardcode == "All" ? "" : cardcode,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          int totalRead = 0;
          int totalUnread = 0;

          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';

            for (String status in ['read', 'unread']) {
              final todoResponse = await DashboardTodoListService.selectTodoList(
                userReportingcode,
                usercode,
                status,
              );

              if (todoResponse.statusCode == 200) {
                final List<dynamic> responseBody = jsonDecode(todoResponse.body);
                if (status == 'read') {
                  totalRead += responseBody.length;
                } else {
                  totalUnread += responseBody.length;
                }
              } else if (todoResponse.statusCode == 204) {
                // No data, count remains zero; this block ensures count is correctly assumed
                if (status == 'read') {
                  totalRead += 0;
                } else {
                  totalUnread += 0;
                }
              } else {
                print('Unexpected status code for $status: ${todoResponse.statusCode}');
              }
            }
          }).toList();

          await Future.wait(apiCalls);

          setState(() {
            horizontalCardData[0]['title'] = totalUnread.toString(); // Index 1: Unread count
            horizontalCardData[1]['title'] = totalRead.toString();   // Index 0: Read count
            countloading = false;
          });

          await fetchMultipleData(); // Continue with further data fetch if needed
        } else {
          setState(() => countloading = false);
        }
      } else {
        setState(() {
          responseMessage = "Failed to fetch role data.";
          countloading = false;
        });
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        countloading = false;
      });
      print("Error123: $e");
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredTodoListData = TodoListData;
      });
      return;
    }
    setState(() {
      _filteredTodoListData = TodoListData.where((product) {
        final itemName = product['opportunityName']?.toString().toLowerCase() ?? '';
        final itemCode = product['customerid']?.toString().toLowerCase() ?? '';
        return itemName.contains(query.toLowerCase()) ||
            itemCode.contains(query.toLowerCase());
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
            builder: (context) => DashboardtodoListTabbar(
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
                    builder: (context) => DashboardtodoListTabbar(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );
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
                        hintText: 'Search Name or Customer ID',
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
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: horizontalCardData.map((data) {
                  final isSelected = selectStatus == data['notifyStatus'];
                  final cardBgColor = isSelected ? Color(0xFFFFCDD2) : cardColor;
                  return Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: cardBgColor,
                      elevation: 10,
                      child: Container(
                        height: 85,
                        width: 3,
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
                              selectStatus = data['notifyStatus'];
                            });
                            print('-----selectStatus------${selectStatus}');
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
                            if(cardCode==costCenterUser){
                              await fetchMultipleData();

                            }
                            else if (changesDropdown == true) {
                              await fetchSingleData(costCenterUser,selectedUser,selectStatus);
                            } else {
                              await fetchMultipleData();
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
                                data['status'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  // color: _getSeasonColor(data['status']),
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
                  print('-----_filteredTodoListData.length,----${_filteredTodoListData}');// Accessing the 'value' list inside the first element of _filteredTodoListData
                  var selectStatusID = item['opportunityID']?.toString() ?? "null";
                  var predictedClosingDate = item['predictedClosingDate']?.toString() ?? "null";
                  var id = item['id']?.toString() ?? "null";
                  var notifyStatus = item['notifyStatus']?.toString() ?? "null";

                  if (predictedClosingDate != 'null') {
                    try {
                      DateTime parsedDate = DateTime.parse(predictedClosingDate);
                      predictedClosingDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  double percentage = item['percentage']?.toDouble() ?? 0.0;
                  var customerid = item['customerid']?.toString() ?? "null";
                  var opportunityName = item['opportunityName']?.toString() ?? "null";
                  var reminderOn = item['reminderOn']?.toString() ?? "null";
                  if (reminderOn != 'null') {
                    try {
                      DateTime parsedDate = DateTime.parse(reminderOn);
                      reminderOn = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var leadDate = item['startDate']?.toString() ?? 'null';
                  if (leadDate != 'null') {
                    try {
                      DateTime parsedDate = DateTime.parse(leadDate);
                      leadDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }

                  var subject = (item['subject']?.toString() ?? 'null');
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
                                    child: Text(  "$opportunityName ($customerid)",
                                      style: TextStyle(color: Color(0xffB40028), fontSize: 16, fontWeight: FontWeight.bold,),
                                    ),
                                  ),
                                  ),

                                  if (notifyStatus == 'unread')
                                    Container(
                                      margin: const EdgeInsets.fromLTRB(0,0, 20,0),
                                      child: SizedBox(
                                        height:30,
                                        child:
                                        ElevatedButton(
                                          child: Text('Read'),
                                          onPressed: () => handleUpdateNotification(id, status),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:Colors.green,


                                            foregroundColor: Colors.white,
                                            textStyle: TextStyle(
                                              fontSize: 17,
                                              fontWeight:FontWeight.normal ,
                                              fontFamily: 'Poppins',
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.all(Radius.circular(10)),
                                            ),
                                          ),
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
                                              Text(
                                                selectStatusID,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Opportunity ID",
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
                                                reminderOn,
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

                                          // Application
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                predictedClosingDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Close Date",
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
                                                percentage.toString(),
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Percentage",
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
                                                leadDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Start Date",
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
                                                subject,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Subject",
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