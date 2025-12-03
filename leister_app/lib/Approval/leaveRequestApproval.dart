import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/ServiceLayerService/PayrollService.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'dart:convert';
import 'package:leister_app/DBServices/LeaveRequestService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
void main() {
  runApp(LeaveRequestApproval());
}

class LeaveRequestApproval extends StatefulWidget {
  @override
  _LeaveRequestApprovalState createState() => _LeaveRequestApprovalState();
}

class _LeaveRequestApprovalState extends State<LeaveRequestApproval> {
  String? cardCode;
  String? username;
  String? branch;
  String? empcode;
  String? empId;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? 'null';
    username =  prefs.getString('name') ?? 'Username';
    branch = prefs.getString('branch') ?? 'null';
    empcode = prefs.getString('empCode') ?? 'null';
    empId = prefs.getString('empId') ?? 'null';

    // diableCheckOut(cardCode,formatteddate);

  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PayrollListView(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent the default back button action
      },
      child:Scaffold(
        appBar:AppBar(
          backgroundColor:Color(0xffB40028),
          title: Text(
            'Leave Request Approval',
            style: TextStyle(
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
                  builder: (context) => PayrollListView(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),



        ),
        // drawer:DrawerScreen(),
        backgroundColor: Color(0xffF0F0F0),
        // backgroundColor: Color(0xFF4CAF50),
        body: WeekCalendar(),
      ),
    );
  }
}

class WeekCalendar extends StatefulWidget {
  @override
  _WeekCalendarState createState() => _WeekCalendarState();
}

class _WeekCalendarState extends State<WeekCalendar> {
  List<Map<String, dynamic>> _LeaveRequestApproval = [];
  bool _isLoading = true;
  String scheduledate = DateFormat('dd-MM-yyyy').format(DateTime.now());
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  String selectedFilter = 'All'; // Initial filter value
  String? username;
  FocusNode _focusNode = FocusNode(); // Create a FocusNode
  @override
  void dispose() {
    _focusNode.dispose(); // Don't forget to dispose the FocusNode
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
  }
  String? cardCode;
  String? JobTitle;
  String? sessionId;

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    JobTitle = prefs.getString('JobTitle') ?? '';
    selectApprovalLeaveRequest(selectedFilter, scheduledate);
    sessionId = prefs.getString('sessionId');

  }

  List<Map<String, dynamic>> _filteredLeaveRequests() {
    if (selectedFilter == 'All') {
      return _LeaveRequestApproval; // Show all requests
    }  else {
      return _LeaveRequestApproval
          .where((request) => request['status'] == selectedFilter)
          .toList(); // Filter by the selected status
    }
  }

  DateTime? selectedDate; // Selected date
  //Api
  List<dynamic> leaveRequestItems = [];
  List<dynamic> filteredleaveRequest = [];
  bool isLoading = true;
  Future<void> selectApprovalLeaveRequest(status, fromDate) async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await LeaveRequestService.selectApproval(status, fromDate);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          leaveRequestItems = data ?? [];
          filteredleaveRequest = leaveRequestItems;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print('Failed to fetch leaveRequestItems: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching leaveRequestItems: $e');
    }
  }
  void showUpdateAccepted() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Leave Request Accepeted Successfully!',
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
                    builder: (context) => LeaveRequestApproval(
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
  void showUpdateReject() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Leave Request Rejected Successfully!',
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
                    builder: (context) => LeaveRequestApproval(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );             },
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
  String _responseMessage="";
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
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => LeaveRequestApproval(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );            },
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
  void showAcceptModal(BuildContext context, String id, List<String> dateList, String empCode, String leavetype,empName,branch,userCode) {
    TextEditingController acceptReasonController = TextEditingController();
    String acceptValue = "";
    String? errorMessage;
    String status = "Accepted";
    String responsemessage = "";
    print('---dateList--------------------${dateList}');
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> sendUpdateRequest( Map<String, dynamic> data) async {
              try {
                final response = await PayrollService.updateApprovalSAP( data);
                if (response.statusCode == 201) {
                  if (kDebugMode) {
                  }
                  showUpdateAccepted();
                } else {
                  setState(() {
                    _responseMessage = jsonDecode(response.body)['message'];
                  });
                  showAlert(_responseMessage);
                }
              } catch (error) {
                print("Error in sendUpdateRequest: $error");
                setState(() {
                  _responseMessage = "Error: $error";
                });
                showAlert("An error occurred while processing the request.");
              }
            }
            Future<void> handleUpdate(sessionId, List<String> dateList) async {
              try {
                List<Future<void>> requests = [];
                for (String date in dateList) {
                  Map<String, dynamic> data = {
                    "U_eid": empCode,
                    "U_EmpCode": userCode,
                    "U_ename": empName,
                    "U_date": date,
                    "U_attd": leavetype,
                    "U_actualattd": leavetype,
                    "U_BlDefine": branch,
                    "U_Type": "R"
                  };
                  print("-------------------- $data");
                  requests.add(sendUpdateRequest( data));
                }
                await Future.wait(requests);

              } catch (error) {
                setState(() {
                  _responseMessage = "Error: $error";
                });
                print("Error in handleUpdate: $error");
              }
            }
            Future<void> handleAdd (String empid, String status, String acceptReason) async {
              try {
                Map<String, dynamic> data = {
                  "status": status,
                  "approvalreason": acceptValue,
                };
                final response = await LeaveRequestService.updateApproval(empid, status, acceptReason, data);
                if (response.statusCode == 200) {
                  if (kDebugMode) {
                  }
                  await handleUpdate(sessionId, dateList);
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
            Future<void> updateSAP() async{
              await  handleAdd(id, status, acceptValue);
            }
            return Dialog(
              insetPadding: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              elevation: 2,
              child: Container(
                padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5),
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.close, color: Colors.grey),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 45),
                      child: Container(
                        width: double.infinity,
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Color(0xffB40028)),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: acceptReasonController,
                          onChanged: (value) {
                            setState(() {
                              acceptValue = value;
                              errorMessage = null; // Clear error on input
                            });
                          },
                          cursorColor: Color(0xffB40028),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Accept Reason',
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(45, 8, 0, 0),
                        child: Text(
                          errorMessage!,
                          style: TextStyle(color: Colors.red, fontSize: 14),
                        ),
                      ),
                    SizedBox(height: 10),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 45),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff09ad31),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (acceptValue.isEmpty) {
                              setState(() {
                                errorMessage = "Please Enter Accept Reason";
                              });
                            } else {
                              updateSAP();
                              Navigator.pop(context);

                            }
                          },
                          child: Text('Accept', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showRejectModal(BuildContext context, String id) {
    TextEditingController rejectReasonController = TextEditingController();
    String status = "Rejected";
    String rejectvalue = "";
    String? errorMessage;
    String responsemessage = "";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Use StatefulBuilder to manage local state inside dialog
          builder: (context, setState) {
            Future<void> handleReject(String empid, String status, String rejectvalue) async {
              try {
                Map<String, dynamic> data = {
                  "status": status,
                  "approvalreason": rejectvalue
                };
                final response = await LeaveRequestService.updateApproval(empid, status, rejectvalue, data);

                if (response.statusCode == 200) {
                  if (context.mounted) {
                  }
                  showUpdateReject();
                } else {
                  setState(() {
                    responsemessage = jsonDecode(response.body)['message'];
                  });
                  showAlert(responsemessage);
                }
              } catch (error) {
                setState(() {
                  responsemessage = "Error: $error";
                });
              }
            }

            void updateReject() {
              handleReject(id, status, rejectvalue);
            }

            return Dialog(
              insetPadding: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              elevation: 2,
              child: Container(
                padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5),
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.close, color: Colors.grey),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 45),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Color(0xffB40028)),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: TextField(
                              controller: rejectReasonController,
                              onChanged: (value) {
                                setState(() {
                                  rejectvalue = value;
                                  errorMessage = null;
                                });
                              },
                              cursorColor: Color(0xffB40028),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Reject Reason',
                                hintStyle: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(45, 8, 0, 0),
                        child: Text(
                          errorMessage!,
                          style: TextStyle(color: Colors.red, fontSize: 14),
                        ),
                      ),
                    SizedBox(height: 10),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 45),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffB40028),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (rejectvalue.isEmpty) {
                              setState(() {
                                errorMessage = "Please Enter Reject Reason"; // Show error message
                              });
                            } else {
                              updateReject();
                            }
                          },
                          child: Text('Reject', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showAddEventModal(BuildContext context,String id,dateList,empCod,leavetype,empName,branch,userCode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Ensures full width and height options
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (BuildContext context) {
        return Container(
          width: MediaQuery
              .of(context)
              .size
              .width, // Full width of the screen
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quick Access',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 10),
              Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child:
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround, // Spread the columns evenly in the row
                    crossAxisAlignment: CrossAxisAlignment.center, // Center the row items vertically
                    children: [
                      // First Action
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center, // Align icon and text in the center of the column
                        crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                        children: [
                          GestureDetector(
                            onTap: () {
                              showRejectModal(context,id);
                            },
                            child: Image.asset(
                              'assets/reject.jpeg', // Replace with your image asset
                              height: 35,
                              width: 35,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 5), // Add spacing between the icon and text
                          Text(
                            'Reject',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 17,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center, // Ensure text is aligned to the center
                          ),
                        ],
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center, // Align icon and text in the center of the column
                        crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                        children: [
                          GestureDetector(
                            onTap: () {
                              showAcceptModal(context,id,dateList,empCod,leavetype,empName,branch,userCode);
                            },
                            child: Image.asset(
                              'assets/accept.jpeg', // Replace with your image asset
                              height: 35,
                              width: 35,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 5), // Add spacing between the icon and text
                          Text(
                            'Accept',
                            style:TextStyle(
                              color: Colors.black,
                              fontSize: 17,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center, // Ensure text is aligned to the center
                          ),
                        ],
                      ),
                    ],
                  )



              ),

              SizedBox(height: 20),
            ],
          ),

        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return
      Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(0, 0, 0, 10),
            color: Colors.white,
            child: TableCalendar(
              firstDay: DateTime.utc(2023, 1, 1),
              lastDay: DateTime.utc(2050, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                if (!isSameDay(_selectedDay, selectedDay)) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                    scheduledate = _formatDate(selectedDay);
                    loadUserData();
                  });
                }
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              headerStyle: HeaderStyle(
                titleTextStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
                weekendStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
              calendarStyle: CalendarStyle(
                defaultTextStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
                todayTextStyle: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
                selectedTextStyle: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w800),
              ),
              calendarBuilders: CalendarBuilders(
                selectedBuilder: (context, date, events) => Container(
                  margin: const EdgeInsets.all(4.0),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(0xffB40028),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                todayBuilder: (context, date, events) => Container(
                  margin: const EdgeInsets.all(4.0),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:  Color(0xFFFFCDD2),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 25, 15, 5),
            child: DropdownButtonFormField<String>(
              value: selectedFilter,
              icon: Icon(Icons.arrow_drop_down),
              elevation: 8,
              style: TextStyle(color: Colors.black, fontSize: 18),
              decoration: InputDecoration(
                contentPadding:
                EdgeInsets.symmetric(vertical: 16, horizontal: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Color(0xffB40028), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Color(0xffB40028), width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Color(0xffB40028), width: 2),
                ),
              ),
              onChanged: (String? newValue) {
                setState(() {
                  selectedFilter = newValue!;
                });
                loadUserData();
              },
              items: ['All','Pending', 'Accepted','Rejected']

                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 10),
          filteredleaveRequest.isEmpty && !isLoading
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
              shrinkWrap: true,  // Ensures the list takes only the required space
              physics: BouncingScrollPhysics(), // Improves scrolling behavior
              itemCount: filteredleaveRequest.length,
              itemBuilder: (context, index) {
                var item = filteredleaveRequest[index];
                var empName = (item['empName']?.toString() ?? "").isEmpty ? "null" : item['empName']?.toString() ?? "null";
                var balanceLeaveDays = (item['balanceLeaveDays']?.toString() ?? "").isEmpty ? "null" : item['balanceLeaveDays']?.toString() ?? "null";
                var fromDate = (item['fromDate']?.toString() ?? "").isEmpty ? "null" : item['fromDate']?.toString() ?? "null";
                var toDate = (item['toDate']?.toString() ?? "").isEmpty ? "null" : item['toDate']?.toString() ?? "null";
                var id = (item['id']?.toString() ?? "").isEmpty ? "null" : item['id']?.toString() ?? "null";
                var reason = (item['reason']?.toString() ?? "").isEmpty ? "null" : item['reason']?.toString() ?? "null";
                var status = (item['status']?.toString() ?? "").isEmpty ? "null" : item['status']?.toString() ?? "null";
                var empCode = (item['empCode']?.toString() ?? "").isEmpty ? "null" : item['empCode']?.toString() ?? "null";
                var leavetype = (item['leavetype']?.toString() ?? "").isEmpty ? "null" : item['leavetype']?.toString() ?? "null";
                var empId = (item['empId']?.toString() ?? "").isEmpty ? "null" : item['empId']?.toString() ?? "null";
                var userCode = (item['userCode']?.toString() ?? "").isEmpty ? "null" : item['userCode']?.toString() ?? "null";
                var branch = (item['branch']?.toString() ?? "").isEmpty ? "null" : item['branch']?.toString() ?? "null";




                List<String> dateList = [];
                if (fromDate != "null" && toDate != "null") {
                  DateTime startDate = DateFormat("dd-MM-yyyy").parse(fromDate);
                  DateTime endDate = DateFormat("dd-MM-yyyy").parse(toDate);
                  for (DateTime date = startDate;
                  date.isBefore(endDate.add(Duration(days: 1)));
                  date = date.add(Duration(days: 1))) {
                    dateList.add(DateFormat("yyyy-MM-dd").format(date));
                  }
                } else {
                  print("Invalid date range");
                }
                Color statusColor = Colors.black;
                if (status == "Accepted") {
                  statusColor = Colors.green;
                } else if (status == "Rejected") {
                  statusColor = Color(0xffB40028);
                }            return
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                    child: Card(
                      child:
                      Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,                    elevation: 0,
                            padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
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
                              Container(
                                margin: const EdgeInsets.fromLTRB(0, 0, 0, 0), // Margin added for better alignment
                                decoration: BoxDecoration(
                                  color: Color(0xFFFFE5E5), // Light red background color
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(15),     // Top-left corner
                                    topRight: Radius.circular(15),    // Top-right corner
                                    bottomLeft: Radius.circular(4),  // Bottom-left corner
                                    bottomRight: Radius.circular(4), // Bottom-right corner
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Aligns text and icon at both ends
                                  children: [
                                    Container(
                                      margin: EdgeInsets.fromLTRB(25, 0, 0, 0),
                                      child: Text(
                                        "$empName ($empId)",
                                        style: TextStyle(
                                          color: Color(0xffB40028),
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: FaIcon(
                                        FontAwesomeIcons.ellipsisV,
                                        size: 15,
                                        color: (status == "Accepted" || status == "Rejected")
                                            ? Colors.grey  // Disabled color
                                            : Color(0xffB40028), // Active color
                                      ),
                                      onPressed: (status == "Accepted" || status == "Rejected")
                                          ? null  // Disable the button
                                          : () {
                                        showAddEventModal(context, id, dateList, empCode, leavetype,empName,branch,userCode);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 10,),
                              Padding(
                                padding: const EdgeInsets.only(left: 25.0, right: 16.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                fromDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                              Text(
                                                "From Date",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                              SizedBox(height: 5),
                                              Text(
                                                reason,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                              Text(
                                                "Reason",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                              SizedBox(height: 10),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                toDate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                              Text(
                                                "To Date",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 5),
                                          Text(
                                            status,
                                            style: TextStyle(
                                              color: statusColor, // Apply the conditional color
                                              fontSize: 15,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                          Text(
                                            "Status",
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 15,
                                              fontWeight: FontWeight.normal,
                                            ),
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
      );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd-MM-yyyy').format(date);
  }
}
