import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/TravelManagement/TravelManagementListView.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravelDetails.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravelPlanListView.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravellerDetails.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddTravelPlan extends StatefulWidget {
  @override
  AddTravelPlanState createState() => AddTravelPlanState();
}

class AddTravelPlanState extends State<AddTravelPlan> {

  String? selectTravelType;
  List<Map<String, dynamic>> TravelTypeItems = [
    {
      "Name": "Demestic",
      "Code": "M",
    },
  ];
String notes='';
  TextEditingController notesController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  //Work Start Date
  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController startdateController = TextEditingController();
  //Demainder On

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

      });
    }
  }

  void _showenddatePicker() {
    showDatePicker(
        context: context,
        initialDate: DateTime.now(),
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


  @override
  void initState() {
    super.initState();
    startdate = DateTime.now();
    startdateFormat = DateFormat('dd-MM-yyyy').format(startdate);
    startdateController.text = startdateFormat;

    enddate = DateTime.now();
    enddateFormat = DateFormat('dd-MM-yyyy').format(enddate);
    enddateController.text = enddateFormat;
    getSessionId();
  }
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

  }
  String responseMessage = "";

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => TravelPlanListView(

              )),
              (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Plan',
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
              Navigator.of(context).pop(); // Close the alert
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (context) => TravelPlanListView()),
                    (Route<dynamic> route) => false,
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
                  text: 'Travel Type', // Default style applied here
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
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                // Change to int
                value: selectTravelType, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectTravelType = newValue;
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
                items: TravelTypeItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Travel Type',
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
                  text: 'From Date', // Default style applied here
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
                  text: 'To Date', // Default style applied here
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
                  text: 'Notes to travel desk/agent', // Default style applied here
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
                      controller: notesController,
                      onChanged: (value) {
                        setState(() {
                          notes = value;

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
            SizedBox(
              height: 20,
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10,4, 0,4),
              decoration: BoxDecoration(
                color: Color(0xffE1E2E3),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center, // important
                children: [
                  Text(
                    "Traveller's Details",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xffB40028),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios_outlined,
                      color: Color(0xffB40028),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close current screen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TravellerDetails(),
                        ),
                            (Route<dynamic> route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10,4, 0,4),
              decoration: BoxDecoration(
                color: Color(0xffE1E2E3),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center, // important
                children: [
                  Text(
                    "Travel Details",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xffB40028),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios_outlined,
                      color: Color(0xffB40028),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close current screen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TravelDetails(),
                        ),
                            (Route<dynamic> route) => false,
                      );
                    },
                  ),
                ],
              ),
            )

          ],
        ),
      ),
    );
  }
}
