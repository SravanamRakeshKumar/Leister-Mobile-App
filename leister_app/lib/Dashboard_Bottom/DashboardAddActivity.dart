import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DashboardSalesOpportunityAddActivityService.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLeads.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/TotalOutstandingService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:flutter/foundation.dart';
import '../DBServices/ServiceLayerService/FCMTokenService.dart';
import 'package:leister_app/Dashboard.dart';

class DashboardAddActivity extends StatefulWidget {
  final String opportunityId;
  final String opportunityName;
  final String cardcode;


  const DashboardAddActivity({
    Key? key,
    required this.opportunityId,
    required this.opportunityName,
    required this.cardcode,

  }) : super(key: key);

  @override
  DashboardAddActivityState createState() => DashboardAddActivityState();
}

class DashboardAddActivityState extends State<DashboardAddActivity> {
  late String cardCode;
  late String cardName;

  String? salesPersonCode;
  String? employeeID;
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    employeeID = prefs.getString('employeeID') ?? '';

    fetchSegment();
      fetchContactPerson( cardCode);
    fetchActivityType();

  }

  int? selectcontactperson;
  List<Map<String, dynamic>> contactpersonItems = [];
  Future<void> fetchContactPerson( cardCode) async {
    try {
      final response =
      await DropdownService.selectContactPerson( cardCode);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            contactpersonItems = [
              ...data['value']
                  .map<Map<String, dynamic>>((item) => {
                "ContactPersonCode": item['ContactPersonCode'],
                "ContactPersonName": item['ContactPersonName']
              })
                  .toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  int? selectSegment;
  List<Map<String, dynamic>> segmentItems = [];

  Future<void> fetchSegment() async {
    try {
      final response = await DropdownService.selectSegment();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            segmentItems = [
              ...data['value']
                  .map<Map<String, dynamic>>((item) => {
                "SegmentCode": item['SegmentCode'],
                "SegmentName": item['SegmentName']
              })
                  .toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

//SOAddActivity
  String? selectedOpportunityLine; // This will hold the selected line number
   Future<void> fetchSOAddActivity() async {
    final opprId = opportunityIdController.text.trim();

    if (opprId.isEmpty) {
      print("⚠️ Skipping API call: Opportunity ID is empty.");
      return;
    }

    try {
      final response = await DropdownService.getSOAddActivityLine(opprId);
      final Map<String, dynamic> data = jsonDecode(response.body);

      print('🔎 Opportunity ID: $opprId');
      print('📦 Full API Response: ${response.body}');

      final List<dynamic> values = data['value'] ?? [];
      print('🔍 Values from response: $values');

      final openLine = values.firstWhere(
            (item) => item['Status']?.toString().trim().toUpperCase() == 'O',
        orElse: () => null,
      );

      print('🟡 Matching Open Line: $openLine');

      setState(() {
        selectedOpportunityLine =
        openLine != null ? openLine['Line'].toString() : null;
      });

      print('✅ selectedOpportunityLine set to: $selectedOpportunityLine');
    } catch (error) {
      print('❌ Error fetching SO Add Activity Line: $error');
    }
  }








  String? selectActivityType;
  List<Map<String, dynamic>> activityTypeItems = [
    // {
    //   "Name": "Meeting",
    //   "Code": "M",
    // },
    // {
    //   "Name": "Phone call",
    //   "Code": "C",
    // },
    // {
    //   "Name": "Note",
    //   "Code": "E",
    // },
    // {
    //   "Name": "Compaign",
    //   "Code": "P",
    // },
    // {
    //   "Name": "others",
    //   "Code": "N",
    // },
  ];
  Future<void> fetchActivityType() async {
    try {
      final response = await DropdownService.selectActivityTypeDropdown();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            activityTypeItems = [
              ...data['value']
              //     .map<Map<String, dynamic>>((item) => {
              //   "SegmentCode": item['SegmentCode'],
              //   "SegmentName": item['SegmentName']
              // })
                  .toList()
            ];
            print('activityTypeItems*******${activityTypeItems}');
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  //filed variable
  String product = '';
  String notes = '';
  String newcontactPerson = '';
  //Error
  String segmentError = '';
  String contactpersonError = '';
  String productError = '';
  String notesError = '';
  String newcontactPersonError = '';
  String activitytypeError = '';

  //Fielkd Controller
  TextEditingController productController = TextEditingController();
  TextEditingController notesController = TextEditingController();
  TextEditingController newcontactpersonController = TextEditingController();

  void handleSubmit() {
    setState(() {
      if (selectSegment == null) {
        segmentError = 'Please Select Segment';
      } else {
        segmentError = '';
      }
      if (selectcontactperson == null) {
        contactpersonError = 'Please Select Contact Person';
      } else {
        contactpersonError = '';
      }
      if (productController.text.isEmpty) {
        productError = 'Please Enter Product';
      }
      if (notesController.text.isEmpty) {
        notesError = 'Please Enter Notes';
      }
      if (selectActivityType == null) {
        activitytypeError = 'Please Select Activity Type';
      }
    });
    if (segmentError != null &&
        contactpersonError != null &&
        notesError.isEmpty &&
        productError.isEmpty &&
        activitytypeError != null) {
      handleAdd( );
    }
  }

  final TextEditingController dateController = TextEditingController();
  //Work Start Date
  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController startdateController = TextEditingController();
  //Demainder On

  // final TextEditingController remindonController = TextEditingController();
  final TextEditingController opportunityIdController = TextEditingController();
  final TextEditingController opportunityNameController = TextEditingController();

  DateTime enddate = DateTime.now();
  String enddateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController enddateController = TextEditingController();
  void _showstartdatePicker() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: startdate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        startdate = pickedDate;
        startdateFormat = DateFormat("dd-MM-yyyy").format(startdate);
        startdateController.text = startdateFormat;

        // Update "Remind On" date as one day before "Start Date"
        // remindondate = startdate.subtract(Duration(days: 1));
        // remindondateFormat = DateFormat("dd-MM-yyyy").format(remindondate!);
        // remindonController.text = remindondateFormat!;
      });
    }
  }

  void _showenddatePicker() {
    showDatePicker(
        context: context,
        initialDate: enddate,
        firstDate: DateTime(2000),
        lastDate: DateTime(2050))
        .then((value) => {
      setState(() {
        if (value != null) {
          enddate = value;
          enddateFormat = DateFormat('dd-MM-yyyy').format(enddate);
          enddateController.text = enddateFormat;
        }
      })
    });
  }
//RemindOn Date

  DateTime remindondate= DateTime.now();
  String remindondateFormat  = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController remindonController = TextEditingController();

  void _showremindondatePicker() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: remindondate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        remindondate = pickedDate;
        remindondateFormat = DateFormat("dd-MM-yyyy").format(remindondate);
        remindonController.text = remindondateFormat;

      });
    }
  }
  late TimeOfDay workstarttime;

  // WorkStartTime
  void showWorkStartTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((value) {
      if (value != null) {
        setState(() {
          workstarttime = value;
        });
      }
    });
  }

  //Work End Time
  late TimeOfDay workendtime;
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
  @override
  void initState() {
    super.initState();

    cardCode = widget.cardcode;
    opportunityIdController.text = widget.opportunityId;
    opportunityNameController.text = widget.opportunityName;

    // Set Start Date as today
    startdate = DateTime.now();
    startdateFormat = DateFormat('dd-MM-yyyy').format(startdate);
    startdateController.text = startdateFormat;

    // // Set "Remind On" date as one day before Start Date

    // remindondate = DateTime.now();
    // remindondateFormat = DateFormat('dd-MM-yyyy').format(remindondate);
    // remindonController.text = remindondateFormat;

    // Set End Date as today
    enddate = DateTime.now();
    enddateFormat = DateFormat('dd-MM-yyyy').format(enddate);
    enddateController.text = enddateFormat;

    // Set Default Work Start & End Times
    workstarttime = TimeOfDay.now();
    workendtime = TimeOfDay.now();

    getSessionId();
    // Now call fetchSOAddActivity with controller text assigned
    fetchSOAddActivity();
    // fetchActivityType();
  }

  // @override
  // void initState() {
  //   super.initState();
  //   cardCode = widget.OutstandingId;
  //   cardName = widget.customername;
  //   remindondateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  //   enddateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  //   startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  //   workstarttime = TimeOfDay.now();
  //   workendtime = TimeOfDay.now();
  //   startdateController.text = startdateFormat;
  //   enddateController.text = enddateFormat;
  //   getSessionId();
  // }

  String responseMessage = "";
  String _responseMessage = "";

  String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final formattedTime = DateFormat('HH:mm:ss').format(
      DateTime(now.year, now.month, now.day, time.hour, time.minute),
    );
    return formattedTime;
  }
  bool buttondisable = false;


  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });
    try {

      String formattedStartDate = DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(startdateController.text));
      // String formattedRemindonDate = DateFormat("yyyy-MM-dd")
      //     .format(DateFormat("dd-MM-yyyy").parse(remindonController.text));
      String formattedEndDate = DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(enddateController.text));
      String? formattedRemindonDate = remindonController.text.isEmpty
          ? null
          : DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(remindonController.text));
      // Activity Data Payload
      final data = {
        "CardCode": cardCode,
        "ActivityDate": formattedRemindonDate,
        "StartDate": formattedStartDate,
        "Activity": "M",
        "U_Type_of_Activity":selectActivityType,
        "CloseDate": formattedEndDate,
        "Notes": notes,
        "Details": product,
        "Subject": selectSegment,
        "ContactPersonCode": selectcontactperson ?? newcontactPerson,
        "StartTime": formatTime(workstarttime),
        "EndTime": formatTime(workendtime),
        "SalesEmployee": salesPersonCode,
        "ParentObjectId":opportunityIdController.text,
        "SalesOpportunityId": opportunityIdController.text,
        "SalesOpportunityLine":selectedOpportunityLine,
        "ParentObjectType": 97,
        "HandledByEmployee":employeeID
      };

      print('-------- Activity Data -------- $data');

      final response = await DashboardSalesOpportunityAddActivityService.addActivity(data);

      if (response.statusCode == 201) {
        print("✅ Activity Added Successfully!");
        showCustomDialog();
      }

      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to update Sales Opportunity Remark.";
        });
        print("❌ Error Response Message: $_responseMessage");
        showAlertt(_responseMessage, title: "❌ Error");
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: ${error.toString()}";
      });
      showAlertt(_responseMessage, title: "❌ Error");
    }
    finally {
      setState(() {
        buttondisable = false;
      });
    }
  }

  void showAlertt(String message, {String title = "Notification", Widget? navigateTo}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog first
                if (navigateTo != null) {
                  // Navigate after closing the dialog
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => navigateTo),
                  );
                }
              },
            )
          ],
        );
      },
    );
  }

  Future<void> handleTokensForSalesperson() async {
    try {
      if (salesPersonCode == null) {
        print('⚠️ No SalesPerson Code available. Cannot fetch FCM token.');
        return;
      }

      // Fetch FCM Tokens using salesPersonCode
      List<dynamic> tokens = await FCMTokenService.getTokensBySalesperson(
          salesPersonCode.toString());

      if (tokens.isEmpty) {
        print('🚨 No FCM tokens found for SalesPersonCode: $salesPersonCode');
        return;
      }

      // Loop through each token and call handleTokenAdd
      for (var tokenData in tokens) {
        String? fcmToken = tokenData['token'];
        if (fcmToken != null) {
          await handleTokenAdd(fcmToken);
        }
      }
    } catch (error) {
      print("❌ Error fetching tokens: ${error.toString()}");
    }
  }




  Future<void> handleTokenAdd(String fcmToken) async {
    try {
      if (salesPersonCode == null) {
        print('⚠️ No SalesPerson Code available. Cannot fetch FCM token.');
        return;
      }

      // Convert date formats
      String formattedStartDate = DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(startdateController.text));
      String formattedRemindonDate = DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(remindonController.text));
      String formattedEndDate = DateFormat("yyyy-MM-dd")
          .format(DateFormat("dd-MM-yyyy").parse(enddateController.text));

      // Token Activity Data Payload
      final data1 = {
        "remainderOn": formattedRemindonDate,
        "salespersonCode": salesPersonCode.toString(),
        "cardCode": cardCode,
        "activityDate": formattedRemindonDate,
        "startDate": formattedStartDate,
        "closeDate": formattedEndDate,
        "activity": selectActivityType,
        "details": product,
        "subject": selectSegment,
        "contactPersonCode": selectcontactperson ?? newcontactPerson,
        "startTime": formatTime(workstarttime),
        "endTime": formatTime(workendtime),
        "notes": notes,
        "salesEmployee": salesPersonCode.toString(),
        "ParentObjectId":opportunityIdController.text,
        "SalesOpportunityId": opportunityIdController.text,
        "SalesOpportunityLine":selectedOpportunityLine,
        "ParentObjectType": 97,
        "firebaseToken": fcmToken,
      };

      print('-------- Token Activity Data -------- $data1');

      // Send API Request
      final response1 = await TotalOutstandingService.addTokenActivity(data1);

      if (response1.statusCode == 201) {
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response1.body);
        setState(() {
          _responseMessage = responseData['error']['message']['value'] ?? "Failed to update lead.";
              "Failed to update Sales Opportunity Remark.";
        });
        print("❌ Error Response Message: $_responseMessage");
        showAlertt(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: ${error.toString()}";
      });
      showAlertt(_responseMessage);
    }
  }

  // Atert Message
  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            "Activity added successfully!",
            style: TextStyle(
              color: Colors.black,
              fontSize: 15, // Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => SalesOpportunityLeads(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );// Navigate back to RaiseTicket and remove previous routes
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15, // Customize Ok button text color
                ),
              ),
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
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SalesOpportunityLeads(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Add Activity',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            // onPressed: (){},
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SalesOpportunityLeads(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              ); // Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        // drawer: DrawerScreen(),
        backgroundColor: Color(0xFFFFFFFF),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 25,
            horizontal: 20,
          ),
          children: [
            SizedBox(
              height: 15,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Opportunity Id', // Default style applied here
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
                      controller: opportunityIdController,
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
                        readOnly:true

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
                  text: 'Opportunity Name', // Default style applied here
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
                      controller: opportunityNameController,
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
                        readOnly:true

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
                  text: 'Activity Type', // Default style applied here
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                // Change to int
                value: selectActivityType, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectActivityType = newValue;
                    activitytypeError = '';
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: activityTypeItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Activity Type',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  activitytypeError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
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
                  text: 'Start Date', // Default style applied here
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
                      controller: startdateController,
                      readOnly: true,
                      onTap: _showstartdatePicker,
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
                            size: 20,
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: _showstartdatePicker,
                        ),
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
                  text: 'End Date', // Default style applied here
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
                      controller: enddateController,
                    readOnly: true,
                    onTap:_showenddatePicker,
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
                            size: 20,
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: _showenddatePicker,
                        ),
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
                  text: 'Segment', // Default style applied here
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<int>(
                // Change to int
                value: selectSegment, // Store selected SegmentCode
                onChanged: (int? newValue) {
                  setState(() {
                    selectSegment = newValue;
                    segmentError = '';
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: segmentItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<int>(
                    value: item['SegmentCode'], // Use SegmentCode (int)
                    child:
                    Text(item['SegmentName'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Segment',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  segmentError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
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
                  text: 'Contact Person', // Default style applied here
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<int>(
                // Change to int
                value: selectcontactperson, // Store selected SegmentCode
                onChanged: (int? newValue) {
                  setState(() {
                    selectcontactperson = newValue;
                    contactpersonError = '';
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: contactpersonItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<int>(
                    value: item['ContactPersonCode'], // Use SegmentCode (int)
                    child: Text(
                        item['ContactPersonName'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Contact Person',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  contactpersonError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            if (selectcontactperson == 'Others') ...[
              Align(
                alignment: Alignment.topLeft,
                child: Text.rich(
                  TextSpan(
                    text: 'New Contact Person', // Default style applied here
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
                      cursorColor:
                      Color(0xffB40028), // Change cursor color to green
                    )),
                child: SizedBox(
                  height: 53.0, // Adjust the height of TextField
                  child: Column(
                    children: [
                      TextField(
                        controller: newcontactpersonController,
                        onChanged: (value) {
                          setState(() {
                            newcontactPerson = value;
                            newcontactPersonError = '';
                          });
                        },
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
                    newcontactPersonError, // Display error message
                    style: TextStyle(
                      fontSize: 14,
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
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Product', // Default style applied here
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
                      controller: productController,
                      onChanged: (value) {
                        setState(() {
                          product = value;
                          productError = '';
                        });
                      },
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
                  productError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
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
                  text: 'Start Time', // Default style applied here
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
                    readOnly: true,
                    onTap:showWorkStartTimePicker,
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
                            size: 20,
                            Icons.access_time_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: showWorkStartTimePicker,
                        ),
                      ),
                      controller: TextEditingController(
                          text: workstarttime.format(context)),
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
                  text: 'End Time', // Default style applied here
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
                    readOnly: true,
                    onTap: showWorkEndTimePicker,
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
                            size: 20,
                            Icons.access_time_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: showWorkEndTimePicker,
                        ),
                      ),
                      controller: TextEditingController(
                          text: workendtime.format(context)),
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
                  text: 'Notes', // Default style applied here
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
                      controller: notesController,
                      onChanged: (value) {
                        setState(() {
                          notes = value;
                          notesError = '';
                        });
                      },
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
                  notesError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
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
                  text: 'Remind on', // Default style applied here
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
                      controller: remindonController,
                      readOnly: true,
                      onTap: _showremindondatePicker,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(color: Colors.black54), // Optional label style
                        hintText: "Select Remind on",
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
                            size: 20,
                            Icons.calendar_month_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: _showremindondatePicker,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Submit'),
                onPressed: buttondisable ? null : handleSubmit, // Disable button if buttondisable is true

                style: ElevatedButton.styleFrom(
                  backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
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
            )
          ],
        ),
      ),
    );
  }
}
