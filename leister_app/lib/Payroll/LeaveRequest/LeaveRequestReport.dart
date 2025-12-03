import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/Payroll/LeaveRequest/LeaveRequestDetails.dart';
import 'package:leister_app/Payroll/LeaveRequest/leaverequest.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'dart:convert';
import 'package:leister_app/DBServices/LeaveRequestService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
void main() {
  runApp(LeaveRequestReport());
}

class LeaveRequestReport extends StatefulWidget {
  @override
  _LeaveRequestReportState createState() => _LeaveRequestReportState();
}

class _LeaveRequestReportState extends State<LeaveRequestReport> {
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
            'Leave Request',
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
              );// Navig
            },
          ),
        ),
        backgroundColor: Color(0xffF0F0F0),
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
  List<Map<String, dynamic>> _LeaveRequestReport = [];
  bool _isLoading = true;
  String scheduledate = DateFormat('dd-MM-yyyy').format(DateTime.now());
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  String? username;
  FocusNode _focusNode = FocusNode(); // Create a FocusNode
  @override
  void dispose() {
    _focusNode.dispose(); // Don't forget to dispose the FocusNode
    super.dispose();
  }


  DateTime? selectedDate; // Selected date
  List<dynamic> leaveRequestItems = [];
  List<dynamic> filteredleaveRequest = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;
  String responseMessage = '';
  Map<String, dynamic>? report;
  Future<void> editClick(String id) async {
    try {
      final response = await LeaveRequestService.selectViewLeaveRequest(id);

      if (!mounted) return; // ✅ Prevent execution if the widget is unmounted

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);

        if (responseBody.isNotEmpty && responseBody[0] != null) {
          report = responseBody[0];  // ✅ Assign the first item in the response

          // ✅ Ensure widget is still mounted before navigating
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LeaveRequest(
                  data: report, // ✅ Passing the fetched data
                ),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('No report data available')),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to fetch Inspection Report: ${response.statusCode}')),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exception occurred: $error')),
        );
      }
    }
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
  }
  String? cardCode;
  String? JobTitle;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    JobTitle = prefs.getString('JobTitle') ?? '';
    if (JobTitle =="HR") {
      selectLeaveRequestAll(scheduledate);
    }
    else {
      selectLeaveRequest(cardCode!,scheduledate);
    }
  }
  Future<void> selectLeaveRequestAll(scheduledate) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await LeaveRequestService.selectAllLeaveRequest(scheduledate);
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
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching leaveRequestItems: $e');
    }
  }
  Future<void> selectLeaveRequest(employeeId,createdAt) async {
    if (cardCode == null || cardCode!.isEmpty) {
      setState(() {
        responseMessage = "Card Code is not valid";
      });
      return;
    }
    setState(() {
      isLoading = true;
    });
    try {
      final response = await LeaveRequestService.selectLeaveRequest(employeeId,createdAt);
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
  showAddEventModal(context,empName,totalLeaveDays,usedLeaveDays,balanceLeaveDays,fromDate,toDate,empId,id,attchment,requestDays,leavetype,reason,status){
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LeaveRequestDetails(
                                      empName: empName,
                                      leavetype: leavetype,
                                      totalLeaveDays: totalLeaveDays,
                                      usedLeaveDays: usedLeaveDays,
                                      balanceLeaveDays: balanceLeaveDays,
                                      fromDate: fromDate,
                                      toDate: toDate,
                                      attchment: attchment,
                                      requestDays: requestDays,
                                      reason: reason,
                                      status:status),
                                ),
                              );
                            },
                            child: Image.asset(
                              'assets/view.png', // Replace with your image asset
                              height: 35,
                              width: 35,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 5), // Add spacing between the icon and text
                          Text(
                            'View',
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
                      if (JobTitle == "HR") ...[
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: (status == "Accepted" || status == "Rejected") ? null : () => editClick(id),
                              child: Opacity(
                                opacity: (status == "Accepted" || status == "Rejected") ? 0.5 : 1.0, // Reduce opacity when disabled
                                child: Image.asset(
                                  'assets/edit.png',
                                  height: 35,
                                  width: 35,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Edit',
                              style: TextStyle(
                                color: (status == "Accepted" || status == "Rejected") ? Colors.grey : Colors.black, // Gray color when disabled
                                fontSize: 17,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ],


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
    return Scaffold(
        body: Column(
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
              shrinkWrap: true, // Ensures the list takes the required space
              itemCount: filteredleaveRequest.length,
              itemBuilder: (context, index) {
                var item = filteredleaveRequest[index];
                var empName = (item['empName']?.toString() ?? "").isEmpty ? "null" : item['empName']?.toString() ?? "null";
                var empId = (item['empId']?.toString() ?? "").isEmpty ? "null" : item['empId']?.toString() ?? "null";
                var totalLeaveDays = (item['totalLeaveDays'] ?? "").toString().isEmpty ? "null" : item['totalLeaveDays']?.toString() ?? "null";
                var usedLeaveDays = (item['usedLeaveDays']?.toString() ?? "").isEmpty ? "null" : item['usedLeaveDays']?.toString() ?? "null";
                var balanceLeaveDays = (item['balanceLeaveDays']?.toString() ?? "").isEmpty ? "null" : item['balanceLeaveDays']?.toString() ?? "null";
                var fromDate = (item['fromDate']?.toString() ?? "").isEmpty ? "null" : item['fromDate']?.toString() ?? "null";
                var toDate = (item['toDate']?.toString() ?? "").isEmpty ? "null" : item['toDate']?.toString() ?? "null";
                var requestDays = (item['requestDays']?.toString() ?? "").isEmpty ? "null" : item['requestDays']?.toString() ?? "null";
                var attchment = (item['attchment']?.toString() ?? "").isEmpty ? "null" : item['attchment']?.toString() ?? "null";
                var id = (item['id']?.toString() ?? "").isEmpty ? "null" : item['id']?.toString() ?? "null";
                var leavetype = (item['leavetype']?.toString() ?? "").isEmpty ? "null" : item['leavetype']?.toString() ?? "null";
                var reason = (item['reason']?.toString() ?? "").isEmpty ? "null" : item['reason']?.toString() ?? "null";
                var status = (item['status']?.toString() ?? "").isEmpty ? "null" : item['status']?.toString() ?? "null";
                Color statusColor = Colors.black;
                if (status == "Accepted") {
                  statusColor = Colors.green;
                } else if (status == "Rejected") {
                  statusColor = Color(0xffB40028);
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
                  child: Card(
                    child: Container(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {},
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                              decoration: BoxDecoration(
                                color: Color(0xFFFFE5E5),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  topRight: Radius.circular(15),
                                  bottomLeft: Radius.circular(4),
                                  bottomRight: Radius.circular(4),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    margin: EdgeInsets.fromLTRB(25, 0, 0, 0),
                                    child: Text(
                                      empName,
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
                                      color: Color(0xffB40028),
                                    ),
                                    onPressed: () {
                                      showAddEventModal(context,empName,totalLeaveDays,usedLeaveDays,balanceLeaveDays,fromDate,toDate,empId,id,attchment,requestDays,leavetype,reason,status);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.only(left: 25.0, right: 16.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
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
                                          usedLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Used Leave Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          totalLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Total Leave Days",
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
                                  Expanded(
                                    child: Column(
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
                                        SizedBox(height: 5),
                                        Text(
                                          balanceLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Balance Leave Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          status,
                                          style: TextStyle(
                                            color: statusColor,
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
                            SizedBox(height: 10),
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
          floatingActionButton: MediaQuery.of(context).viewInsets.bottom == 0
              ? FloatingActionButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LeaveRequest(),
                ),
              );
            },
            child: Icon(
              Icons.add,
              color: Colors.white,
            ),
            backgroundColor: Color(0xffB40028),
          )
              : null,

      );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd-MM-yyyy').format(date);
  }
}
