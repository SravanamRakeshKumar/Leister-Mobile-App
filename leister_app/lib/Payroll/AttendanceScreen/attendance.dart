import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/AttendanceService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/PayrollService.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Attendance extends StatefulWidget {
  final Map<String, dynamic>? data;
  const Attendance({this.data});
  
  @override
  State<Attendance> createState() => _AttendanceState();
}

class _AttendanceState extends State<Attendance> {
  DateTime _date = DateTime.now();
  DateFormat _dateFormat = DateFormat('dd-MM-yyyy');
  DateFormat _timeFormat = DateFormat('hh:mm a');
  late Timer _timer;
  DateTime _dateTime = DateTime.now();
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;
  String _punchMessage = '';
  
  String? formatteddate;
  String? formattedtime;
  String? currentdatetime;
  String? cardCode;
  String? username;
  String? branch;
  String? empcode;
  String? empId;
  
  bool checkInStatus = false;
  bool checkOutStatus = false;
  bool isLoading = true;
  String CheckInError = "";
  TextEditingController _punchController = TextEditingController();
  String _responseMessage = '';
  String? selectType = "Office";
  
  final List<Map<String, dynamic>> TypeItems = [
    {"Name": "Office", "Code": "Office"},
    {"Name": "WFH", "Code": "WFH"},
  ];
  
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? 'null';
    username = prefs.getString('name') ?? 'Username';
    branch = prefs.getString('branch') ?? 'null';
    empcode = prefs.getString('empCode') ?? 'null';
    empId = prefs.getString('empId') ?? 'null';
    
    if (cardCode != null && formatteddate != null) {
      selectdisable(cardCode!, formatteddate!);
    }
  }
  
  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    formatteddate = DateFormat('dd-MM-yyyy').format(now);
    formattedtime = DateFormat('hh:mm a').format(now);
    currentdatetime = '$formatteddate $formattedtime';
    
    loadUserData();
    _startTimer();
  }
  
  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
  
  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _dateTime = DateTime.now();
      });
    });
  }
  
  Future<void> selectdisable(String empId, String attendancedate) async {
    try {
      final response = await AttendanceService.selectdisable(empId, attendancedate);
      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          checkInStatus = data["Check-in"] ?? false;
          checkOutStatus = data["Check-out"] ?? false;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching attendanceItems: $e');
    }
  }
  
  void handleSubmit() {
    setState(() {
      CheckInError = '';
      if (_punchController.text.isEmpty) {
        CheckInError = 'This field is required !';
      }
    });
    if (CheckInError.isEmpty) {
      handleAdd();
    }
  }
  
  void handleCheckOutSubmit() {
    setState(() {
      CheckInError = '';
      if (_punchController.text.isEmpty) {
        CheckInError = 'This field is required !';
      }
    });
    if (CheckInError.isEmpty) {
      updateCheckout();
    }
  }

  
Future<void> _authenticateWithBiometrics({required String action}) async {
  bool authenticated = false;
  
  try {
    authenticated = await auth.authenticate(
      localizedReason: 'Scan your fingerprint to $action',
      // Remove options parameter entirely
    );
  } catch (e) {
    print("Error: $e");
    authenticated = false;
  }
  
  setState(() {
    _isAuthenticated = authenticated;
    _punchMessage = authenticated ? 'Punch successful!' : 'Authentication failed!';
    _punchController.text = _punchMessage;
    CheckInError = "";
  });
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(authenticated ? 'Authentication successful!' : 'Authentication failed!')),
  );
}

  
  // Future<void> _authenticateWithBiometrics({required String action}) async {
  //   bool authenticated = false;
    
  //   try {
  //     bool canCheckBiometrics = await auth.canCheckBiometrics;
  //     List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();
      
  //     if (!canCheckBiometrics || availableBiometrics.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Biometric authentication not available!')),
  //       );
  //       return;
  //     }
      
  //     authenticated = await auth.authenticate(
  //       localizedReason: 'Scan your fingerprint to $action',
  //       options: AuthenticationOptions(
  //         stickyAuth: true,
  //         biometricOnly: true,
  //       ),
  //     );
  //   } catch (e) {
  //     print("Error: $e");
  //   }
    
  //   setState(() {
  //     _isAuthenticated = authenticated;
  //     _punchMessage = authenticated ? 'Punch successful!' : 'Authentication failed!';
  //     _punchController.text = _punchMessage;
  //     CheckInError = "";
  //   });
    
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(content: Text(authenticated ? 'Authentication successful!' : 'Authentication failed! Please try again.')),
  //   );
  // }
  
  Future<void> handleAdd() async {
    final DateFormat timeFormat = DateFormat('hh:mm a');
    String formattedTime = timeFormat.format(_dateTime);
    
    try {
      final data = {
        "costCenter": cardCode,
        "empName": username,
        "attendancesType": selectType,
        "attendancesDate": _dateFormat.format(_date),
        "empCode": empcode,
        "branch": branch,
        "empId": empId,
        "attendanceStatus": [
          {
            "type": "Check-in",
            "time": formattedTime,
            "date": _dateFormat.format(_date),
            "punch": "Punch Successfully!",
          },
          {
            "type": "Check-out",
            "time": "N/A",
            "date": _dateFormat.format(_date),
            "punch": "",
            "status": false
          },
        ],
        "createdAt": formatteddate,
      };
      
      final response = await AttendanceService.addAttendance(data);
      
      if (response.statusCode == 200) {
        setState(() {
          checkInStatus = true;
        });
        showCustomDialog('Check In Successfully!');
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
      showAlert(_responseMessage);
    }
  }
  
  Future<void> updateCheckout() async {
    await handleUpdateCheckout(cardCode!, _dateFormat.format(_date));
  }
  
  Future<void> handleUpdateCheckout(String empId, String attendancesDate) async {
    try {
      final DateFormat timeFormat = DateFormat('hh:mm a');
      String formattedTime = timeFormat.format(_dateTime);
      
      final data = {
        "type": "Check-out",
        "time": formattedTime,
        "date": _dateFormat.format(_date),
        "punch": _punchController.text,
      };
      
      final response = await AttendanceService.updatecheckout(empId, attendancesDate, data);
      
      if (response.statusCode == 200) {
        await handleUpdateCheckootSAP();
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
      showAlert(_responseMessage);
    }
  }
  
  Future<void> handleUpdateCheckootSAP() async {
    try {
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      final data = {
        "U_eid": empId,
        "U_EmpCode": empcode,
        "U_ename": username,
        "U_date": dateFormat.format(_date),
        "U_attd": "P",
        "U_actualattd": "P",
        "U_BlDefine": branch,
        "U_Type": "R"
      };
      
      final response = await PayrollService.addttendance(data);
      
      if (response.statusCode == 201) {
        setState(() {
          checkOutStatus = true;
        });
        showCustomDialog('Check Out Successfully!');
      } else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['error']['message']['value'] ?? "Failed to update Check Out";
        });
        showAlert(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: ${error.toString()}";
      });
      showAlert(_responseMessage);
    }
  }
  
  void showCustomDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            message,
            style: TextStyle(color: Colors.black, fontSize: 15),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => PayrollListView()),
                  (Route<dynamic> route) => false,
                );
              },
              child: Text('Ok', style: TextStyle(color: Colors.black, fontSize: 15)),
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
              onPressed: () => Navigator.pop(context),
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
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => PayrollListView()),
          (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Attendance',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => PayrollListView()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: ListView(
          padding: const EdgeInsets.symmetric(vertical: 25.0, horizontal: 23),
          children: [
            // ... [Rest of the UI code remains the same - it's already correct]
            // The UI code from your original file is fine, just use the corrected variables above
      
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
            SizedBox(
              height: 10,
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
                child:Column(
                  children: [
                    TextField(
                      controller: _punchController,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Press fingerprint to punch',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.fingerprint, size: 30),
                          onPressed: () {
                            _authenticateWithBiometrics(action: 'mark attendance');
                          },
                        ),
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        // border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),

              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  CheckInError, // Display error message
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            // SizedBox(
            //   height: 10,
            // ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Date',// Default style applied here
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
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                            size: 20,
                          ),
                          onPressed: null,
                        ),
                      ),
                      readOnly: true,
                      controller: TextEditingController(
                        text: _dateFormat.format(_date),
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
                  text: 'Time',// Default style applied here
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
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.timer_sharp,
                            color: Color(0xffB40028),
                            size:20,
                          ),
                          onPressed: null,
                        ),
                      ),
                      readOnly: true,
                      controller: TextEditingController(
                        text: _timeFormat.format(_dateTime),
                      ),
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
              child: ElevatedButton(
                child: Text('Check In'),
                onPressed:  checkInStatus ? null : handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xffB40028),
                  foregroundColor: Colors.white,
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Check Out'),
                onPressed:  (!checkInStatus || checkOutStatus) ? null : handleCheckOutSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xffB40028),
                  foregroundColor: Colors.white,
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
