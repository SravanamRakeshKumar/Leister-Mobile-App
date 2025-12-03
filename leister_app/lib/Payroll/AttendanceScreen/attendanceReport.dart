import 'package:flutter/cupertino.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/DBServices/AttendanceService.dart';
import 'package:leister_app/Payroll/AttendanceScreen/AttendanceDetails.dart';
import 'package:leister_app/Payroll/AttendanceScreen/EditAttendance.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
void main() {
  runApp(AttendanceReport());
}

class AttendanceReport extends StatefulWidget {
  @override
  _AttendanceReportState createState() => _AttendanceReportState();
}

class _AttendanceReportState extends State<AttendanceReport> {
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
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => PayrollListView()),
              (route) => false,
        );
        return false; // Prevent the default back button action
      },
      child:Scaffold(
        appBar:AppBar(
          backgroundColor:Color(0xffB40028),
          title: Text(
            'Attendance Report',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => PayrollListView()),
                    (Route<dynamic> route) => false,
              ); // Navig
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
  List<dynamic> attendanceItems = [];
  List<dynamic> filteredattendance = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;
  String responseMessage = '';
  showAddEventModal(context, empName, attendancesType, attendancesDate, attendancesDuration,attendances,attendanceStatus,empId,
      String id,){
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
                                  builder: (context) => AttendanceDetails(  empName: empName,
                                    attendancesType: attendancesType,
                                    attendancesDate: attendancesDate,
                                    attendancesDuration: attendancesDuration,
                                    attendances: attendances,
                                    attendanceStatus:attendanceStatus,
                                  ),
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
                      // if (JobTitle == "General") ...[
                      //   Column(
                      //     mainAxisAlignment: MainAxisAlignment.center,
                      //     // Align icon and text in the center of the column
                      //     crossAxisAlignment: CrossAxisAlignment.center,
                      //     // Center-align the content horizontally in the column
                      //     children: [
                      //       GestureDetector(
                      //         onTap: () => editClick(id),
                      //         child: Image.asset(
                      //           'assets/edit.png', // Replace with your image asset
                      //           height: 35,
                      //           width: 35,
                      //           fit: BoxFit.cover,
                      //         ),
                      //       ),
                      //       SizedBox(height: 5),
                      //       // Add spacing between the icon and text
                      //       Text(
                      //         'Edit',
                      //         style: TextStyle(
                      //           color: Colors.black,
                      //           fontSize: 17,
                      //           fontFamily: 'Poppins',
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //         textAlign: TextAlign
                      //             .center, // Ensure text is aligned to the center
                      //       ),
                      //     ],
                      //   ),
                      // ]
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
      selectAttendanceAll(scheduledate);
    }
    else {
      selectAttendance(cardCode!,scheduledate);
    }
  }
  Future<void> selectAttendanceAll(scheduledate) async {
    try {
      final response = await AttendanceService.selectAllAttendance(scheduledate);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          attendanceItems = data ?? [];
          filteredattendance = attendanceItems;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print('Failed to fetch attendanceItems: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching attendanceItems: $e');
    }
  }
  Map<String, dynamic>? report;

  Future<void> editClick(String id) async {
    try {
      final response = await AttendanceService.selectViewAttendance(id);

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
                builder: (context) => EditAttendance(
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


  Future<void> selectAttendance(cardCode,scheduledate) async {
    if (cardCode == null || cardCode!.isEmpty) {
      setState(() {
        responseMessage = "Card Code is not valid";
      });
      return;
    }
    try {
      final response = await AttendanceService.selectAttendance(cardCode,scheduledate);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          attendanceItems = data ?? [];
          filteredattendance = attendanceItems;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print('Failed to fetch attendanceItems: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching attendanceItems: $e');
    }
  }

  TextEditingController _searchController = TextEditingController();
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredattendance = attendanceItems;
      });
      return;
    }
    setState(() {
      filteredattendance = attendanceItems.where((report) {
        return (report['empName'] as String).toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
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

          SizedBox(height: 10),
          filteredattendance.isEmpty && !isLoading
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
          ) : Expanded(
            child: ListView.builder(
              shrinkWrap: true, // Ensures the list takes the required space
              itemCount: filteredattendance.length,
              itemBuilder: (context, index) {
                var item = filteredattendance[index];
                var empName = item['empName']?.toString() ?? "null";
                var empId = item['empId']?.toString() ?? "null";
                var attendancesType = item['attendancesType'] ?? "null";
                var attendancesDate = item['attendancesDate']?.toString() ?? "null";
                var attendances = (item['attendances']?.toString().trim().isEmpty ?? true) ? "null" : item['attendances'].toString();
                var attendancesDuration = item['attendancesDuration']?.toString() ?? "null";
                List<Map<String, dynamic>> attendanceStatus = [];
                if (item['attendanceStatus'] != null && item['attendanceStatus'] is List) {
                  attendanceStatus = List<Map<String, dynamic>>.from(item['attendanceStatus']);
                }
                var id = item['id']?.toString() ?? "null";

                var rawAttendanceStatus = item['attendanceStatus'];
                if (rawAttendanceStatus != null) {
                  if (rawAttendanceStatus is String) {
                    try {
                      attendanceStatus = List<Map<String, dynamic>>.from(jsonDecode(rawAttendanceStatus));
                    } catch (e) {
                      print('Error decoding AttendanceStatus: $e');
                    }
                  } else if (rawAttendanceStatus is List) {
                    attendanceStatus = List<Map<String, dynamic>>.from(rawAttendanceStatus);
                  }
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
                                      showAddEventModal(context,empName,attendancesType,attendancesDate,attendancesDuration,attendances,attendanceStatus,empId,id);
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
                                          attendancesType,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Type",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          attendancesDate,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Date",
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
                                          attendances,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Attendances",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          attendancesDuration,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Duration",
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
