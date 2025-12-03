import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/LeaveRequestService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/Payroll/LeaveRequest/LeaveRequestDetails.dart';
import 'package:leister_app/Payroll/LeaveRequest/LeaveRequestReport.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
class LeaveRequest extends StatefulWidget {
  final Map<String, dynamic>? data;
  LeaveRequest({this.data});

  @override
  State<LeaveRequest> createState() => _LeaveRequestState();
}

class _LeaveRequestState extends State<LeaveRequest> {
  late String currentmonth;
  late String currentmonandyr;
  TextEditingController totalLeaveDaysController = TextEditingController();
  TextEditingController requestedDaysController = TextEditingController();
  TextEditingController usedleaveDaysController = TextEditingController();
  TextEditingController reasonController = TextEditingController();
  TextEditingController balanceLeaveDaysController = TextEditingController();
  String reasonvalueError = '';
  String selectedvalueError = '';
  String requestedDaysError = '';
  String fromdateError = '';
  String todateError = '';

  String availableLeaveDaysError = '';
  String usedleaveDaysError = '';
  String reasonvalue = '';
  String requestedDaysvalue = '';
  String availableLeaveDaysvalue = '';
  String usedleaveDaysvalue = '';
  DateTime fromdate = DateTime.now();
  DateTime todate = DateTime.now();
  DateFormat todateFormat = DateFormat('dd-MM-yyyy');
  DateFormat fromdateFormat = DateFormat('dd-MM-yyyy');
  final TextEditingController dateController = TextEditingController();
  int dateDifference = 0;
  final TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();

  void _showfromdatePicker() {
    int balanceLeave = int.tryParse(balanceLeaveDaysController.text) ?? 0;

    if (balanceLeave <= 0) {
      // Leave balance 0 or less: Show alert
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Error"),
          content: Text("You have no leave balance "),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("OK"),
            )
          ],
        ),
      );
      return; // Stop execution. Don't open date picker.
    }

    // If balance is ok, show date picker
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    ).then((value) {
      if (value != null) {
        setState(() {
          fromdate = value;
          fromDateController.text = fromdateFormat.format(value);
          _calculateDateDifference();

          if (selectedvalue == 'S' && dateDifference <= 2) {
            selectedFileName = "";
            showTextField = false;
          }
          fromdateError = "";
        });
      }
    });
  }
  void _showtodatePicker() {
    showDatePicker(
      context: context,
      initialDate: todate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    ).then((value) {
      if (value != null) {
        setState(() {
          todate = value;
          toDateController.text = todateFormat.format(value);
          _calculateDateDifference();
          if (selectedvalue == 'S' && dateDifference <= 2) {
            selectedFileName = "";
            showTextField = false;
          }
        });
        todateError="";
      }
    });
  }
  //DropdownService
  String responseMessage="";
  void getSessionId() async {

    fetchBussinessLine();

  }
  void getCount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    empId = prefs.getString('empId');
    if (empId != null && empId!.isNotEmpty) {

      fetchCount(empId)   ;
    } else {
      setState(() {
        responseMessage = "Session ID is not available";
      });
    }
  }
  String? selectedvalue;
  List<Map<String, dynamic>> selectedvalueItems = [

  ];
  Future<void> fetchBussinessLine() async {
    try {
      final response = await DropdownService.selectLeaveRequestDropdown();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            selectedvalueItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Name": item['LeaveTypeName'],
                "Code": item['LeaveTypeCode']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }

  }//Count Api
  //Count Api
  Map<String, dynamic> selectCount = {};
  Future<void> fetchCount(empId) async {
    try {
      final response = await LeaveRequestService.selectCount(empId);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          selectCount = data ?? [];

        });
      } else {
        setState(() {
        });
        print('Failed to fetch leaveRequestItems: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      setState(() {
      });
      print('Error fetching leaveRequestItems: $e');
    }
  }

  void handleSubmit() {
    setState(() {
      reasonvalueError = '';
      selectedvalueError='';
      if (reasonController.text.isEmpty) {
        reasonvalueError = 'Please Enter Reason';
      }if (selectedvalue == null ) {
        selectedvalueError = 'Please Select Leave';
      } else {
        selectedvalueError = '';
      }
      if (fromDateController.text.isEmpty) {
        fromdateError = 'Please Select From Date';
      }
      if (toDateController.text.isEmpty) {
        todateError = 'Please Select To Date';
      }
    });
    if (reasonvalueError.isEmpty&&
        selectedvalueError!= null&&
        fromdateError.isEmpty&&
        todateError.isEmpty) {
      handleAdd();
    }
  }
  void handleSubmitFileAdd() {
    setState(() {
      reasonvalueError = '';
      selectedvalueError='';
      if (reasonController.text.isEmpty) {
        reasonvalueError = 'Please Enter Reason';
      }if (selectedvalue == null ) {
        selectedvalueError = 'Please Select Leave';
      } else {
        selectedvalueError = '';
      }
      if (selectedFileName.isEmpty) {
        selectedFileNameError = 'Please select a file';
      }
      if (fromDateController.text.isEmpty) {
        fromdateError = 'Please Select From Date';
      }
      if (toDateController.text.isEmpty) {
        todateError = 'Please Select To Date';
      }
    });
    if (reasonvalueError.isEmpty&&
        selectedvalueError!= null &&selectedFileNameError.isEmpty &&
        fromdateError.isEmpty&&
        todateError.isEmpty) {
      handleAdd();
    }
  }
  void handleUpdateSubmit() {
    setState(() {
      reasonvalueError = '';
      selectedvalueError='';
      if (reasonController.text.isEmpty) {
        reasonvalueError = 'Please Enter Reason';
      }if (selectedvalue == null ) {
        selectedvalueError = 'Please Select Leave';
      } else {
        selectedvalueError = '';
      }
      if (fromDateController.text.isEmpty) {
        fromdateError = 'Please Select From Date';
      }
      if (toDateController.text.isEmpty) {
        todateError = 'Please Select To Date';
      }
    });
    if (reasonvalueError.isEmpty&&
        selectedvalueError!= null &&
        fromdateError.isEmpty&&
        todateError.isEmpty ) {
      updateSAP();
    }
  }
  void handleUpdateFileAdd() {
    setState(() {
      reasonvalueError = '';
      selectedvalueError='';
      if (reasonController.text.isEmpty) {
        reasonvalueError = 'Please Enter Reason';
      }if (selectedvalue == null ) {
        selectedvalueError = 'Please Select Leave';
      } else {
        selectedvalueError = '';
      }
      if (selectedFileName.isEmpty) {
        selectedFileNameError = 'Please select a file';
      }
    });
    if (reasonvalueError.isEmpty&&
        selectedvalueError!= null &&selectedFileNameError.isEmpty) {
      handleUpdate();
    }
  }
  //Current Date&Time
  late String formatteddate;
  late String formattedtime;
  late String currentdatetime;
  late String formattedupdatedate;

  void _calculateDateDifference() {
    if (fromDateController.text.isNotEmpty && toDateController.text.isNotEmpty) {
      DateTime fromDate = fromdateFormat.parse(fromDateController.text);
      DateTime toDate = todateFormat.parse(toDateController.text);

      int differenceInDays = toDate.difference(fromDate).inDays + 1;
      int balanceLeave = int.tryParse(balanceLeaveDaysController.text) ?? 0;

      if (balanceLeave <= 0) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Error"),
            content: Text("You have no leave balance "),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    toDateController.clear();
                    dateDifference = 0;
                  });
                },
                child: Text("OK"),
              )
            ],
          ),
        );
      } else if (differenceInDays > balanceLeave) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Leave Limit Exceeded"),
            content: Text("You can't apply more than $balanceLeave day(s) leave."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    toDateController.clear();
                    dateDifference = 0;
                  });
                },
                child: Text("OK"),
              )
            ],
          ),
        );
      } else {
        setState(() {
          dateDifference = differenceInDays;
        });
      }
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
            'Leave Request Added Successfully',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                handleRefreshDisplay();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => LeaveRequestReport(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );// Navigate back to
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color:Colors.black, // Customize Ok button text color
                ),
              ),
            ),

          ],
        );
      },
    );
  }
  void showUpdateDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Leave Request Update Successfully',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                handleRefreshDisplay();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LeaveRequestReport()),
                      (Route<dynamic> route) => false,
                ); // Navigate back to
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color:Colors.black, // Customize Ok button text color
                ),
              ),
            ),

          ],
        );
      },
    );
  }

  void handleRefreshDisplay() {
    setState(() {
      reasonController.clear();
      todate = DateTime.now();
      fromdate = DateTime.now();
      dateDifference = 1;
      Navigator.pop(
        context,
        MaterialPageRoute(
          builder: (context) => LeaveRequestReport(),
        ),
      );
    });
  }

  bool _isLoading = false;
  String availableLeaveDays = '0';
  String usedLeaveDays = '0';
  String _responseMessage = '';


  late String createduser;
  late String createdDate;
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

    // diableCheckIn(cardCode,formatteddate);
    // diableCheckOut(cardCode,formatteddate);

  }
  String id = "";
  int monthsDifference = 0;
  String userId ="";



  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });
    try {
      final data = {
        "empId":cardCode,
        "empName":username,
        "leavetype": selectedvalue,
        "totalLeaveDays":totalLeaveDaysController.text,
        "usedLeaveDays": usedleaveDaysController.text,
        "balanceLeaveDays": balanceLeaveDaysController.text,
        "fromDate": fromdateFormat.format(fromdate),
        "toDate": todateFormat.format(todate),
        "requestDays": dateDifference,
        "reason": reasonvalue,
        "attchment":base64FileContent,
        "empCode":empId,
        "createdAt":formatteddate,
        "userCode":empcode,
        "branch":branch
      };
      print('-------data-----${data}');
      final response = await LeaveRequestService.addLeaveRequest(data);
      if (response.statusCode == 200) {
        if (kDebugMode) {
        }
        showCustomDialog();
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
    finally {
      setState(() {
        buttondisable = false;
      });
    }
  }
  Future<void> handleUpdate() async {
    setState(() {
      buttondisable = true;
    });
    try {

      // print('-------------${formattedupdatedate}');
      final data = {
        "empId": widget.data!['empId'],
        "empName": widget.data!['empName'],
        "leavetype": selectedvalue,
        "totalLeaveDays": totalLeaveDaysController.text,
        "usedLeaveDays": usedleaveDaysController.text,
        "balanceLeaveDays": balanceLeaveDaysController.text,
        "fromDate": fromdateFormat.format(fromdate),
        "toDate": todateFormat.format(todate),
        "requestDays": dateDifference,
        "reason": reasonvalue,
        "attchment": base64FileContent.isNotEmpty
            ? base64FileContent
            : widget.data!['attchment'],
        "empCode":widget.data!['empCode'],
        "createdAt":widget.data!['createdAt'],
        "updatedAt":formattedupdatedate,
        "userCode":widget.data!['userCode'],
        "branch":widget.data!['branch'],
      };

      print('-------data-----${data}');
      final response = await LeaveRequestService.updateLeaveRequest(id, data);

      if (response.statusCode == 200) {
        if (kDebugMode) {
        }
        await handleUpdateASP();
      } else {
        setState(() {
          _responseMessage = jsonDecode(response.body)['message'];
        });
        showAlert(_responseMessage); // Show server-side error message
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: $error";
      });
      showAlert(_responseMessage); // Show any error
    }
    finally {
      setState(() {
        buttondisable = false;
      });
    }
  }
  Future<void> handleUpdateASP() async {
    DateFormat fromdateFormat = DateFormat('dd-MM-yyyy'); // Change format as needed
    DateFormat todateFormat = DateFormat('dd-MM-yyyy');

    String formattedFromDate = fromdateFormat.format(fromdate);
    String formattedToDate = todateFormat.format(todate);
    List<String> dateList = [];
    if (formattedFromDate != "null" && formattedToDate != "null") {
      DateTime startDate = DateFormat("dd-MM-yyyy").parse(formattedFromDate);
      DateTime endDate = DateFormat("dd-MM-yyyy").parse(formattedToDate);
      for (DateTime date = startDate;
      date.isBefore(endDate.add(Duration(days: 1)));
      date = date.add(Duration(days: 1))) {
        dateList.add(DateFormat("yyyy-MM-dd").format(date));
      }
    } else {
      print("Invalid date range");
    }
    try {
      for (String date in dateList) {
        Map<String, dynamic> data = {
          "U_actualattd": selectedvalue,
          "U_attd": selectedvalue,
        };
        final response = await LeaveRequestService.updateLeaveRequestSAP( userId, date,data) ;
        if (response.statusCode == 200) {
          if (kDebugMode) {
          }
          showUpdateDialog();
        } else {
          setState(() {
            _responseMessage = jsonDecode(response.body)['message'];
          });
          showAlert(_responseMessage); // Show server-side error message
        }
      }
    }catch (error) {
      setState(() {
        _responseMessage = "Error: $error";
      });
      showAlert(_responseMessage); // Show any error
    }
  }
  Future<void> updateSAP() async {
    await handleUpdate();
    // await handleUpdateASP();
  }
  // String selectedFileName = '';
  // String selectedFileNameError = '';
  //
  // void openFiles() async {
  //   FilePickerResult? result = await FilePicker.platform.pickFiles();
  //
  //   if (result != null) {
  //     PlatformFile file = result.files.first;
  //     File selectedFile = File(file.path!);
  //     List<int> fileBytes = await selectedFile.readAsBytes();
  //     String base64File = base64Encode(fileBytes);
  //
  //     setState(() {
  //       selectedFileName = base64File;
  //       selectedFileNameError = '';
  //     });
  //   }
  // }
  String selectedFileName = '';  // Stores the actual file name
  String base64FileContent = ''; // Stores the Base64 content
  String selectedFileNameError = '';  // Stores the actual file name

  void openFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      PlatformFile file = result.files.first;
      File selectedFile = File(file.path!);
      List<int> fileBytes = await selectedFile.readAsBytes();
      base64FileContent = base64Encode(fileBytes); // Convert to Base64

      setState(() {
        selectedFileName = file.name; // Store file name
      });

      print("Selected file: $selectedFileName");
      print("Base64 length: ${base64FileContent.length}");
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
  bool showTextField = false; // Flag to control TextField visibility

  String? dateofjoin;

  void calculateMonthsDifference() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    dateofjoin = prefs.getString('dateofjoin');
    print('---dateofjoin------${dateofjoin}');
    if (dateofjoin != null && dateofjoin!.length == 8) {
      int year = int.parse(dateofjoin!.substring(0, 4));
      int month = int.parse(dateofjoin!.substring(4, 6));
      int day = int.parse(dateofjoin!.substring(6, 8));

      DateTime doj = DateTime(year, month, day);
      DateTime today = DateTime.now();

      setState(() {
        monthsDifference = today.difference(doj).inDays ~/ 30;
      });
    }
    else {
    }
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
    getSessionId();
    getCount();
    calculateMonthsDifference();
    totalLeaveDaysController.text = DateFormat('MM').format(DateTime.now());
    final dateFormat = DateFormat('dd-MM-yyyy');

    if (widget.data != null) {
      DateTime now = DateTime.now();
      formatteddate = DateFormat('dd-MM-yyyy').format(now);

      id = widget.data!['id'];
      selectedvalue = widget.data!['leavetype'];

      if (widget.data!['fromDate'] != null && widget.data!['fromDate'].toString().isNotEmpty) {
        fromDateController.text = dateFormat.format(dateFormat.parse(widget.data!['fromDate']));
      } else {
        fromDateController.text = "";
      }

      if (widget.data!['toDate'] != null && widget.data!['toDate'].toString().isNotEmpty) {
        toDateController.text = dateFormat.format(dateFormat.parse(widget.data!['toDate']));
      } else {
        toDateController.text = "";
      }

      formatteddate = widget.data!['updatedAt']?.toString() ?? "";
      userId = widget.data!['balanceLeaveDays'];

      balanceLeaveDaysController.text = widget.data!['balanceLeaveDays']?.toString() ?? "";
      usedleaveDaysController.text = widget.data!['usedLeaveDays']?.toString() ?? "";
      totalLeaveDaysController.text = widget.data!['totalLeaveDays']?.toString() ?? "";
      reasonvalue = widget.data!['reason'] ?? "";
      reasonController.text = reasonvalue;
      selectedFileName = widget.data!['attchment']?.split('/').last ?? "";
      requestedDaysController.text = widget.data!['requestDays'] ?? ""; // Provide a fallback for null attachment
      formattedupdatedate = DateFormat('dd-MM-yyyy').format(now);

    } else {
      formatteddate = DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()).toLowerCase();
      formattedtime = DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()).toLowerCase();
    }

    DateTime now = DateTime.now();
    formatteddate = DateFormat('dd-MM-yyyy').format(now);
    formattedtime = DateFormat('hh:mm a').format(now);
    currentdatetime = '$formatteddate';
    currentmonth = DateTime.now().toString();
    currentmonandyr = DateFormat('MM-yyyy').format(now);
    _calculateDateDifference();
    print(username);
    print(currentmonandyr);
  }

  bool buttondisable = false;
  void usedLeaveCount()async {
    print('--------monthsDifference----${monthsDifference}');
    int balanceLeave = int.tryParse(balanceLeaveDaysController.text) ?? 0;

    if ((selectedvalue == 'CL' || selectedvalue == 'EL' || selectedvalue == 'S') && balanceLeave <= 0) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Error"),
            content: Text(
                balanceLeave == 0
                    ? "You have no balance leave"
                    : "You have no balance leave"
            ),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
    else if (selectedvalue == 'CL' && dateDifference >2)  {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Error"),
            content: Text(
                "You have used 2 days of Casual Leave"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
    else if (selectedvalue == 'S' && dateDifference > 2) {
      if (showTextField == false && selectedFileName.isEmpty) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text("Error"),
              content: Text("You have to upload the attachment."),
              actions: <Widget>[
                TextButton(
                  child: Text("OK"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );

        if (selectedvalue == 'S' &&  dateDifference > 2) {
          setState(() {
            showTextField = true;
          });
        }
      }
      else{handleSubmitFileAdd();}
    }
    else if (selectedvalue == 'EL' && monthsDifference < 6) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Error"),
            content: Text("You cannot apply for EL before 6 months from the Date of Joining"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      return; // Stop further execution
    }
    else {
      handleSubmit();
    }
  }
  void usedLeaveUpdateCount() {
    if (selectedvalue == 'CL' && dateDifference > 2)  {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Error"),
            content: Text(
                "You have used 2 days of Casual Leave"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
    else if (selectedvalue == 'S' && dateDifference > 2) {
      if (showTextField == false && selectedFileName.isEmpty) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text("Error"),
              content: Text("You have to upload the attachment."),
              actions: <Widget>[
                TextButton(
                  child: Text("OK"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );

        if (selectedvalue == 'S' &&  dateDifference > 2) {
          setState(() {
            showTextField = true;
          });
        }
      }
      else{handleUpdateSubmit();}
    }
    else if (selectedvalue == 'EL' && monthsDifference < 6) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Error"),
            content: Text("You cannot apply for EL before 6 months from the Date of Joining"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      return; // Stop further execution
    }
    else {
      handleUpdateSubmit();
    }
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) =>LeaveRequestReport ()),
              (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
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
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LeaveRequestReport()),
                    (Route<dynamic> route) => false,
              ); // Navig
            },
          ),
        ),
        backgroundColor: Color(0xffF0F0F0),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 18,
          ),
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Leave ', // Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                  children: [
                    TextSpan(
                      text: '*', // Different style for the asterisk
                      style: TextStyle(
                        fontSize: 18,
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3),
              ),
              child:
              DropdownButtonFormField<String>(
                value: selectedvalue,
                onChanged: (String? newValue) {
                  setState(() {
                    selectedvalue = newValue;

                    // Fetch Used Leave Days
                    int usedDays = selectCount[newValue] != null
                        ? selectCount[newValue]
                        : 0;
                    usedleaveDaysController.text = usedDays.toString();
                    int totalDays = int.tryParse(totalLeaveDaysController.text) ?? 0;
                    if (selectedvalue ==selectedvalue ){
                      selectedFileName="";
                    }

                    int balanceDays = totalDays - usedDays;
                    balanceLeaveDaysController.text = balanceDays.toString();
                    selectedvalueError='';

                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                items: selectedvalueItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'],
                    child: Text(item['Name'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select Leave'),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  selectedvalueError, // Display error message
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Total Leave Days',// Default style applied here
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
                      controller: totalLeaveDaysController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,


                      ),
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
                  text: 'Used Leave Days',// Default style applied here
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
                      controller: usedleaveDaysController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                      ),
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
                  text: 'Balance Leave Days',// Default style applied here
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
                      controller: balanceLeaveDaysController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(
                              10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,


                      ),
                      readOnly: true,


                    ),


                  ],
                ),
              ),
            ),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'From Date',// Default style applied here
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
                      controller: fromDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        hintText: 'dd-MM-yyyy', // 👈 placeholder
                        suffixIcon: IconButton(
                          icon: Icon(Icons.calendar_month_outlined, color: Color(0xffB40028), size: 20),
                          onPressed: _showfromdatePicker,
                        ),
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
                  fromdateError, // Display error message
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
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
                  text: 'To Date',// Default style applied here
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
                      controller: toDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        hintText: 'dd-MM-yyyy', // 👈 placeholder
                        suffixIcon: IconButton(
                          icon: Icon(Icons.calendar_month_outlined, color: Color(0xffB40028), size: 20),
                          onPressed: _showtodatePicker,
                        ),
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
                  todateError, // Display error message
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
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
                  text: 'Request Days',// Default style applied here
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
                      ),
                      controller: TextEditingController(text: '$dateDifference'),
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
                  text: 'Reason ', // Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                  children: [
                    TextSpan(
                      text: '*', // Different style for the asterisk
                      style: TextStyle(
                        fontSize: 18,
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
                  cursorColor:  Color(0xffB40028),// Change cursor color
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Align error text to left
                children: [
                  SizedBox(
                    height: 70.0, // Adjust the height of TextField
                    child: TextField(
                      controller: reasonController,
                      onChanged: (value) {
                        setState(() {
                          reasonvalue = value;
                          reasonvalueError = '';
                        });
                      },
                      maxLines: null, // Allows TextField to expand
                      expands: true, // Expands inside the SizedBox
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 10), // Adjust padding for height
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10), // Add left margin
                    child: Text(
                      reasonvalueError, // Display error message
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showTextField == true || (selectedFileName?.isNotEmpty ?? false)) ...[
              SizedBox(height: 10),
              Align(
                alignment: Alignment.topLeft,
                child: Text.rich(
                  TextSpan(
                    text: 'Attachment', // Default style applied here
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              SizedBox(height: 5),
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
                        controller: TextEditingController(
                            text: selectedFileName // Display the selected file name
                        ),
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.only(left: 10, right: 10),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(10.0), // Adjust border radius here
                          ),
                          fillColor: Color(0xffE1E2E3), // Gray fill color
                          filled: true,
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.attach_file_outlined,
                              color: Color(0xffB40028),
                              size: 20,
                            ),
                            onPressed: openFiles,
                          ),
                        ),
                        readOnly: true,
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
                    selectedFileNameError, // Display error message
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],

            SizedBox(
              height: 10,
            ),
            widget.data != null
                ?
            SizedBox(
              height: 45,
              child:
              ElevatedButton(
                child: Text('Update'),
                onPressed:buttondisable ? null : usedLeaveUpdateCount ,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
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
            )
                :SizedBox(
              height: 45,
              child:
              ElevatedButton(
                child: Text('Submit'),
                onPressed:buttondisable ? null :usedLeaveCount ,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),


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
          ],
        ),
      ),
    );
  }
}
