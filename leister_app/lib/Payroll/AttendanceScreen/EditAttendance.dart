import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/AttendanceService.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';


class EditAttendance extends StatefulWidget {

  final Map<String, dynamic>? data;

  const EditAttendance({this.data});
  @override
  State<EditAttendance> createState() => _EditAttendanceState();
}

class _EditAttendanceState extends State<EditAttendance> {
  DateTime _date = DateTime.now();
  DateFormat _dateFormat = DateFormat('dd-MM-yyyy');
  DateFormat _timeFormat = DateFormat('hh:mm:ss a');
  late Timer _timer;
  DateTime _dateTime = DateTime.now();
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;
  String _punchMessage = ''; // Track the punch message
  // Current Date&Time
  late String formatteddate;
  late String formattedtime;
  late String currentdatetime;
  String? cardCode;
  String? username;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    username =  prefs.getString('name') ?? 'Username';

  }
  late String createduser;
  late String createdDate;
  String _responseMessage = "";

  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController workstartdateController = TextEditingController();
  //Work Start Date datepicker  Method
  void _showstartdatePicker() {
    showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2050))
        .then((value) => {
      setState(() {
        if (value != null) {
          startdate = value;
          startdateFormat = DateFormat('dd-MM-yyyy').format(startdate);
          workstartdateController.text = startdateFormat;
        }
      })
    });
  }
  //Work Start Date
  DateTime enddate = DateTime.now();
  String enddateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController workenddateController = TextEditingController();
  //Work End Time
  late TimeOfDay workendtime;
  late TimeOfDay workstarttime;
  // WorkEndTime
  void showWorkEndTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((value) {
      setState(() {
        workendtime = value!;
      });
    });
  }
  void showWorkStartTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((value) {
      setState(() {
        workstarttime = value!;
      });
    });
  }

  String id="";
// Work Start Date Picker
  void _showStartDatePicker() {
    showDatePicker(
      context: context,
      initialDate: startdate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    ).then((value) {
      setState(() {
        if (value != null) {
          startdate = value;
          startdateFormat = DateFormat('dd-MM-yyyy').format(startdate);
          workstartdateController.text = startdateFormat; // Bind to Check-in Date
        }
      });
    });
  }

// Work End Date Picker
  void _showEndDatePicker() {
    showDatePicker(
      context: context,
      initialDate: enddate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    ).then((value) {
      setState(() {
        if (value != null) {
          enddate = value;
          enddateFormat = DateFormat('dd-MM-yyyy').format(enddate);
          workenddateController.text = enddateFormat; // Bind to Check-out Date
        }
      });
    });
  }

// Work Start Time Picker


  void initState() {
    super.initState();

    loadUserData();
    workstarttime = TimeOfDay.now();
    workendtime = TimeOfDay.now();
    if (widget.data != null) {
      id = widget.data!['id'] ?? "";
      selectType = widget.data!['attendancesType'] ?? "";
      startdateFormat = widget.data!['attendancesDate'] ?? DateFormat('dd-MM-yyyy').format(DateTime.now());
      workstartdateController.text = startdateFormat;
      workenddateController.text = enddateFormat;
      var attendanceStatus = widget.data!['attendanceStatus'] ?? [];
      String? checkInTime;
      String? checkOutTime; // Default value in case data is missing
      String checkInDate = ''; // To store check-in date
      String checkOutDate = ''; // To store check-out date

      for (var record in attendanceStatus) {
        if (record['type'] == 'Check-in') {
          checkInTime = record['time'];
          checkInDate = record['date'] ?? '';  // Get check-in date
        }  if (record['type'] == 'Check-out') {
          checkOutTime = record['time'];
          checkOutDate = record['date'] ?? '';  // Get check-out date
        }
      }
      checkInTime = checkInTime?.toUpperCase();
      checkOutTime = checkOutTime?.toUpperCase();

      workendtime = checkInTime != null
          ? TimeOfDay.fromDateTime(DateFormat('hh:mm a').parse(checkInTime))
          : TimeOfDay.now();
      workstarttime = checkOutTime != null
          ? TimeOfDay.fromDateTime(DateFormat('hh:mm a').parse(checkOutTime))
          : TimeOfDay.now();

      workstartdateController.text = checkInDate.isEmpty ? startdateFormat : checkInDate;
      workenddateController.text = checkOutDate.isEmpty ? enddateFormat : checkOutDate;
    }
  }
  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _authenticateWithBiometrics({required String action}) async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint to $action',
      );
    } catch (e) {
      print(e);
    }

    setState(() {
      _isAuthenticated = authenticated;
      if (action == 'punch') {
        _punchMessage = authenticated ? 'Punch successful!' : 'Authentication failed!';
      }
    });

    if (!authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Authentication failed! Please try again.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Authentication successful!')),
      );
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
            'Check In Created Successfully!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => PayrollListView()),
                      (Route<dynamic> route) => false,
                ); //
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
  void showCheckout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Check Out Update Successfully!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => PayrollListView()),
                      (Route<dynamic> route) => false,
                ); //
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
  void showCheckin() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Check In Update Successfully!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => PayrollListView()),
                      (Route<dynamic> route) => false,
                ); //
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


  String? selectType = "Office"; // Default to "Office"
  List<Map<String, dynamic>> TypeItems = [
    {
      "Name": "Office",
      "Code": "Office",
    },
    {
      "Name": "WFH",
      "Code": "WFH",
    },
  ];

  Future<void> handleUpdateCheckIn() async {
    try {
      final data = {
        "empId": widget.data!['empId'],
        "empName": widget.data!['empName'],
        "attendancesType": selectType,
        "attendancesDate":workstartdateController.text,
        "attendanceStatus": [
          {
            "type": "Check-in",
            "time": workendtime.format(context),
            "date":workstartdateController.text,
          },
          {
            "type": "Check-out",
            "time":workstarttime.format(context),
            "date":workenddateController.text,
          }
        ]
      };
      print('-------updatedata-----${data}');
      final response = await AttendanceService.updateAttendance(id,data);
      if (response.statusCode == 200) {
        if (kDebugMode) {
        }
        showCheckin();
      } else {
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


  Future<void> handleUpdateCheckout() async {
    try {
      final data = {
        "empId": widget.data!['empId'],
        "empName": widget.data!['empName'],
        "attendancesType": selectType,
        "attendancesDate":workstartdateController.text,
        "attendanceStatus": [
          {
            "type": "Check-in",
            "time": workendtime.format(context),
            "date":workstartdateController.text,
          },
          {
            "type": "Check-out",
            "time":workstarttime.format(context),
            "date":workenddateController.text,
          }
        ]
      };
      print('-------datacheckout-----${data}');
      final response = await AttendanceService.updateAttendance(id,data);
      if (response.statusCode == 200) {
        if (kDebugMode) {
        }
        showCheckout();
      } else {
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar:    AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Attendance',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) =>PayrollListView()),
                    (Route<dynamic> route) => false,
              ); // Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 25.0,
            horizontal: 23,
          ),
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Activity Type',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),

                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                value: selectType, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectType = newValue;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: TypeItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (String)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Punch',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                  children: [
                    TextSpan(
                      text: ' *', // Different style for the asterisk
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.red, // Make the asterisk red
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(Icons.fingerprint_rounded,
                            color: _isAuthenticated ? Colors.green : Colors.grey,size: 20,),
                          onPressed: () => _authenticateWithBiometrics(action: 'punch'),
                        ),
                      ),
                      readOnly: true,
                      controller: TextEditingController(
                        text: _punchMessage,
                      ),
                    ),


                  ],
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Check In Date',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                            size: 20,
                          ),
                          onPressed: _showStartDatePicker, // Bind the Check-in Date picker
                        ),
                      ),
                      controller: workstartdateController,
                      readOnly: true,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: ' Check In Time',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.access_time,
                            color: Color(0xffB40028),
                            size: 20,
                          ),
                          onPressed: showWorkEndTimePicker,
                        ),
                      ),
                      controller:
                      TextEditingController(text: workendtime.format(context)),
                      readOnly: true,
                    ),


                  ],
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Check Out Date',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                            size: 20,
                          ),
                          onPressed: _showEndDatePicker, // Bind the Check-out Date picker
                        ),
                      ),
                      controller: workenddateController,
                      readOnly: true,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: ' Check Out Time',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.access_time,
                            color: Color(0xffB40028),
                            size: 20,
                          ),
                          onPressed: showWorkStartTimePicker,
                        ),
                      ),
                      controller:
                      TextEditingController(text: workstarttime.format(context)),
                      readOnly: true,
                    ),


                  ],
                ),
              ),
            ),
            SizedBox(
              height: 40,
            ),
            SizedBox(
              height: 45,
              child:
              ElevatedButton(
                child: Text('Update'),
                onPressed: handleUpdateCheckIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor:Color(0xffB40028),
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
            // SizedBox(
            //   height: 20,
            // ),
            // SizedBox(
            //   height: 45,
            //   child:
            //   ElevatedButton(
            //     child: Text('Check Out'),
            //     onPressed: handleUpdateCheckout,
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor:Color(0xffB40028),
            //       foregroundColor: Colors.white,
            //       textStyle: TextStyle(
            //         fontSize: 17,
            //         fontWeight:FontWeight.normal ,
            //         fontFamily: 'Poppins',
            //       ),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.all(Radius.circular(10)),
            //       ),
            //     ),
            //   ),
            // )
          ],
        ),
      ),
    );
  }
}
