import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/TravelManagement/TravelPlan/AddTravelPlan.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TravelDetails extends StatefulWidget {
  @override
  TravelDetailsState createState() => TravelDetailsState();
}

class TravelDetailsState extends State<TravelDetails> {

  String? selectFromLocation;
  List<Map<String, dynamic>> FromLocationItems = [
    {
      "Name": "Chennai",
      "Code": "M",
    },
  ];
  String? selectToLocation;
  List<Map<String, dynamic>> ToLocationItems = [
    {
      "Name": "Chennai",
      "Code": "M",
    },
  ];
  String notes='';
  TextEditingController notesController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  //Work Start Date
  DateTime fromdate = DateTime.now();
  String fromdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController fromdateController = TextEditingController();
  //Demainder On

  DateTime todate = DateTime.now();
  String todateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController todateController = TextEditingController();
  void _showfromdatePicker() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: fromdate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        fromdate = pickedDate;
        fromdateFormat = DateFormat("dd-MM-yyyy").format(fromdate);
        fromdateController.text = fromdateFormat;

      });
    }
  }

  void _showtodatePicker() {
    showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2050))
        .then((value) => {
      setState(() {
        if (value != null) {
          todate = value;
          todateFormat = DateFormat('dd-MM-yyyy').format(todate);
          todateController.text = todateFormat;
        }
      })
    });
  }
//Dateoftravel
  DateTime dateoftravel = DateTime.now();
  String dateoftravelFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController dateoftravelController = TextEditingController();
  void dateoftravelPicker() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: dateoftravel,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        dateoftravel = pickedDate;
        dateoftravelFormat = DateFormat("dd-MM-yyyy").format(dateoftravel);
        dateoftravelController.text = dateoftravelFormat;

      });
    }
  }

  @override
  void initState() {
    super.initState();
    fromdate = DateTime.now();
    fromdateFormat = DateFormat('dd-MM-yyyy').format(fromdate);
    fromdateController.text = fromdateFormat;

    todate = DateTime.now();
    todateFormat = DateFormat('dd-MM-yyyy').format(todate);
    todateController.text = todateFormat;
    dateoftravel = DateTime.now();
    dateoftravelFormat = DateFormat('dd-MM-yyyy').format(dateoftravel);
    dateoftravelController.text = dateoftravelFormat;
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
              builder: (context) => AddTravelPlan(

              )),
              (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Travel Details',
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
                    builder: (context) => AddTravelPlan()),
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
              height: 6,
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
                      controller: fromdateController,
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
                          onPressed: _showfromdatePicker,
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
                      controller: todateController,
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
                          onPressed: _showtodatePicker,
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
                  text: 'Date of Travel', // Default style applied here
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
                      controller: dateoftravelController,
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
                          onPressed: dateoftravelPicker,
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
                  text: 'From Location', // Default style applied here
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
                value: selectFromLocation, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectFromLocation = newValue;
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
                items: FromLocationItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select From Location',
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
                  text: 'To Location', // Default style applied here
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
                value: selectToLocation, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectToLocation = newValue;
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
                items: ToLocationItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select To Location',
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
                  text: 'Mode of Travel', // Default style applied here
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
                value: selectToLocation, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectToLocation = newValue;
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
                items: ToLocationItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select To Location',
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
                  text: 'Purpose of Travel', // Default style applied here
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
                value: selectToLocation, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectToLocation = newValue;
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
                items: ToLocationItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Purpose of Travel',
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
                  text: 'Booking Details', // Default style applied here
                  style: TextStyle(
                    fontSize: 17,
                    color: Color(0xffB40028),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,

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
