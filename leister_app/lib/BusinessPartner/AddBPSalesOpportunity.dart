import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerTab.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BusinessPartnerService.dart';

class AddBPSalesOpportunity extends StatefulWidget {

  final String OutstandingId;
  final String customername;
  const AddBPSalesOpportunity({Key? key,
    required this.OutstandingId,
    required this.customername
  }) : super(key: key);
  @override
  AddBPSalesOpportunityState createState() => AddBPSalesOpportunityState();
}

class AddBPSalesOpportunityState extends State<AddBPSalesOpportunity> {
  late String cardCode;
  late String cardName;
  String? selectSource1;
  List<Map<String, dynamic>> source1Items = [

  ];
  Future<void> fetchSource1() async {
    try {
      final response = await DropdownService.selectSource1();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            source1Items = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Source1Code": item['Source1Code'],
                "Source1Name": item['Source1Name']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  String? selectSource2;
  List<Map<String, dynamic>> source2Items = [

  ];
  Future<void> fetchSource2( selectSource1) async {
    if (selectSource1 == null || selectSource1.isEmpty) return;  // Prevent API call if null/empty
    try {
      final response = await DropdownService.selectSource2(selectSource1);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            source2Items = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Source2code": item['Source2code'],
                "Source2Name": item['Source2Name']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }

  }
  int? selectcontactperson;
  List<Map<String, dynamic>> salespersonItems = [];
  Future<void> fetchContactPerson(cardCode) async {
    try {
      final response = await DropdownService.selectContactPerson(cardCode);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            salespersonItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "ContactPersonCode": item['ContactPersonCode'],
                "ContactPersonName": item['ContactPersonName']
              }).toList()
            ];
          });
        }

      }
    } catch (error) {
      print('Error: $error');
    }
  }
  String source1Error='';
  String source2Error='';
  String contactpersonError='';
  String industryError = '';
  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController workstartdateController = TextEditingController();
  String product = '';
  String remark='';
  String newsource2='';
  String opportunityname = '';
  String opportunitynameError='';
  String productError = '';
  TextEditingController productController = TextEditingController();
  TextEditingController remarkController = TextEditingController();
  TextEditingController opportunitynameController = TextEditingController();
  TextEditingController newsource2Controller = TextEditingController();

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
  String? selectapplication;
  List<Map<String, dynamic>>applicationItems = [];
  Future<void> fetchApplication() async {
    try {
      final response = await DropdownService.selectApplication();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            applicationItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "ApplicationCode": item['ApplicationCode'],
                "ApplicationName": item['ApplicationName']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }

  }

  String applicationError= '';
  String? selectProduct;
  String businesslineError= '';
  List<Map<String, dynamic>> productItems = [];
  Future<void> fetchproduct(selectapplication) async {
    try {
      final response = await DropdownService.selectProduct( selectapplication);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            productItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Code": item['Code'],
                "Name": item['Name']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  void initState() {
    super.initState();
    cardCode=widget.OutstandingId;
    cardName=widget.customername;
    startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    workstartdateController.text = startdateFormat;
    getSessionId();
    loadUserData();
    // fetchSource2(sessionId,selectSource1);

  }
  String? bline;
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
      fetchApplication();
      fetchContactPerson(cardCode);
      fetchSource1();
      fetchSource2(selectSource1);
      fetchBussinessLine();
      fetchproduct(selectapplication);

  }
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
  }
  String? businessline;
  List<Map<String, dynamic>> businesslineItems = [

  ];
  Future<void> fetchBussinessLine() async {
    try {
      final response = await DropdownService.selectbline();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            businesslineItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Bline": item['Bline'],
                "Bline": item['Bline']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }

  }
  bool buttondisable = false;
  void handleSubmit() {

    setState(() {
      if (selectcontactperson == null ) {
        contactpersonError = 'Please Select Contact Person';
      } else {
        contactpersonError = '';
      }
      if (selectProduct == null ) {
        productError = 'Please Select Product';
      }
      if (opportunitynameController.text.isEmpty) {
        opportunitynameError = 'Please Enter Opportunity Name';
      }

      if (selectSource1 == null ) {
        source1Error = 'Please Select Source 1';
      } else {
        source1Error = '';
      }
      if (selectSource1 == null) {
        source1Error = 'Please Select Source 1';
      }
      if (source2Items!.isEmpty) {
        if (newsource2Controller.text.isEmpty) {
          source2Error = 'Please Enter Source 2';
        } else {
          source2Error = '';  // Clear error if a value is entered
        }
      } else {
        if (selectSource2 == null) {
          source2Error = 'Please Select Source 2';
        } else {
          source2Error = '';  // Clear error if a value is selected
        }
      }
      if (selectapplication == null ) {
        applicationError = 'Please Select Application';
      } else {
        applicationError = '';
      }
      if (businessline == null ) {
        businesslineError = 'Please Select Business Line';
      } else {
        businesslineError = '';
      }
    });
    if (
    opportunitynameError.isEmpty
        &&
        contactpersonError != null &&
        productError!= null&&
        source1Error != null &&
        source2Error != null &&
        applicationError != null&&
        businesslineError!=null

    )
    {
      handleAdd(cardCode);
    }
  }

  String responseMessage = "";
  String _responseMessage = "";

  Future<void> handleAdd(cardCode) async {
    setState(() {
      buttondisable = true;
    });
    try {
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(workstartdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      final data = {
        "CardCode":cardCode,
        "OpportunityName": opportunityname,
        "StartDate": formattedStartDate,
        "U_Product_List": selectProduct,
        "ContactPerson": selectcontactperson,
        "U_Source1": selectSource1,
        "U_Source2": selectSource2,
        "U_BLine": businessline,
        "Industry": 22,
        "Remarks": remark,
        "U_Application": selectapplication,
        "SalesOpportunitiesLines": [
          {
            "MaxLocalTotal": 1.0,
          }
        ]
      };
      print('-----------datas---${data}');
      final response = await BusinessPartnerService.addsalesOpportunity(cardCode, data);
      if (response.statusCode == 201) {
        if (kDebugMode) {
        }
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to update Sales Opportunity Remark.";
        });
        print("Error Response Message: $_responseMessage");
        showAlert(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: ${error.toString()}";
      });
      showAlert(_responseMessage); // Show error message properly
    }
    finally {
      setState(() {
        buttondisable = false;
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

  // Atert Message
  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Sales Opportunity created successfully!',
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
                    builder: (context) => BusinessPartnerTab(
                      OutstandingId: cardCode,
                      customername: cardName,
                    ),
                  ),
                ); // Navigate back to RaiseTicket and remove previous routes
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

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BusinessPartnerTab(
              OutstandingId: cardCode,
              customername: cardName,
            ),
          ),
        );        // Navigate to OutStandingView and remove previous routes

        return false; // Prevent default back action
      },
      child: Scaffold(

        appBar:
        AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Add Sales Opportunity',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading:
          IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            // onPressed: (){},
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BusinessPartnerTab(
                    OutstandingId: cardCode,
                    customername: cardName,
                  ),
                ),
              ); // Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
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
                  text: 'Opportunity Name',// Default style applied here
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
                      controller: opportunitynameController,
                      onChanged: (value) {
                        setState(() {
                          opportunityname=value;
                          opportunitynameError = '';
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
                  opportunitynameError, // Display error message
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
                  text: 'Application',// Default style applied here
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
                color: Color(0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                value: selectapplication, // Keep null initially to show hint
                onChanged: (String? newValue) {
                  setState(() {
                    selectapplication = newValue;
                    applicationError='';
                  });
                  fetchproduct( selectapplication);
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028),size: 30,),
                items: applicationItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['ApplicationCode'] ?? '', // Ensure SegmentName is a String
                    child: Text(item['ApplicationName'] ?? ''), // Handle null SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Application', // Displayed when selectSegment is null
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  applicationError, // Display error message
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
                  text: 'Start Date',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                  // children: [
                  //   TextSpan(
                  //     text: ' *', // Different style for the asterisk
                  //     style: TextStyle(
                  //       fontSize: 15,
                  //       color: Colors.red, // Make the asterisk red
                  //       fontWeight: FontWeight.bold,
                  //       fontFamily: 'Poppins',
                  //     ),
                  //   ),
                  // ],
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
                      controller: workstartdateController,
                    readOnly: true,
                    onTap:_showstartdatePicker,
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
                            color:Color(0xffB40028),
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
              height: 20,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Contact Person',// Default style applied here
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
                color: Color(0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<int>( // Change to int
                value: selectcontactperson, // Store selected SegmentCode
                onChanged: (int? newValue) {
                  setState(() {
                    selectcontactperson = newValue;
                    contactpersonError='';
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028),size: 30,),
                items: salespersonItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<int>(
                    value: item['ContactPersonCode'], // Use SegmentCode (int)
                    child: Text(item['ContactPersonName'] ?? ''), // Display SegmentName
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
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Source 1',// Default style applied here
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
                color: Color(0xffE1E2E3), // Gray background color for the container
              ),
              child:
              DropdownButtonFormField<String>(
                value: selectSource1,
                onChanged: (String? newValue) {
                  setState(() {
                    selectSource1 = newValue;
                    source2Items = [];  // Clear previous Source 2 data
                    selectSource2 = null; // Reset Source 2 selection
                    // source2Error = '';
                    source1Error = '';

                  });

                  if (newValue != null) {
                    fetchSource2( newValue); // Fetch Source 2 after selecting Source 1
                  }
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                items: source1Items.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Source1Code'] ?? '',
                    child: Text(item['Source1Name'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select Source 1'),
              ),

              // DropdownButtonFormField<String>(
              //   value: selectSource1, // Keep null initially to show hint
              //   onChanged: (String? newValue) {
              //     setState(() {
              //       selectSource1 = newValue;
              //       source2Error='';
              //     });
              //   },
              //   decoration: InputDecoration(
              //     border: InputBorder.none,
              //     contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              //   ),
              //   icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028),size: 30,),
              //   items: source1Items.map((Map<String, dynamic> item) {
              //     return DropdownMenuItem<String>(
              //       value: item['Source1Code'] ?? '', // Ensure SegmentName is a String
              //       child: Text(item['Source1Name'] ?? ''), // Handle null SegmentName
              //     );
              //   }).toList(),
              //   hint: Text(
              //     'Select Source 1', // Displayed when selectSegment is null
              //   ),
              // ),

            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  source1Error, // Display error message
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
                  text: 'Source 2',// Default style applied here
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
            (source2Items!.isEmpty)
                ? Theme(
              data: ThemeData(
                textSelectionTheme: TextSelectionThemeData(
                  cursorColor: Color(0xffB40028),
                ),
              ),
              child: TextField(
                controller: newsource2Controller,
                onChanged: (value) {
                  setState(() {
                    selectSource2 = value;
                    source2Error = '';
                  });
                },

                decoration: InputDecoration(
                  contentPadding: EdgeInsets.only(left: 10, right: 10),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  fillColor: Color(0xffE1E2E3),
                  filled: true,
                ),
              ),
            )
                :
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3),
              ),
              child:
              DropdownButtonFormField<String>(
                value: selectSource2,
                onChanged: (String? newValue) {
                  setState(() {
                    selectSource2 = newValue;
                    source2Error = '';
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                items: source2Items.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Source2Name'] ?? '',
                    child: Text(item['Source2Name'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select Source 2'),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  source2Error, // Display error message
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
                  text: 'Remark',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                  // children: [
                  //   TextSpan(
                  //     text: ' *', // Different style for the asterisk
                  //     style: TextStyle(
                  //       fontSize: 15,
                  //       color: Colors.red, // Make the asterisk red
                  //       fontWeight: FontWeight.bold,
                  //       fontFamily: 'Poppins',
                  //     ),
                  //   ),
                  // ],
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
                      controller: remarkController,
                      onChanged: (value) {
                        setState(() {
                          remark=value;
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

            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Product',// Default style applied here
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
                color: Color(0xffE1E2E3),
              ),
              child: DropdownButtonFormField<String>(
                value: selectProduct,
                onChanged: (String? newValue) {
                  setState(() {
                    selectProduct = newValue;
                    productError="";
                  });
                },

                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                items: productItems.map((item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'] ?? '',
                    child: Text(item['Name'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select Product'),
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
                  text: 'Business Line',// Default style applied here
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
                color: Color(0xffE1E2E3),
              ),
              child:
              DropdownButtonFormField<String>(
                value: businessline,
                onChanged: (String? newValue) {
                  setState(() {
                    businessline = newValue;
                    businesslineError="";
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                items: businesslineItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Bline'] ?? '',
                    child: Text(item['Bline'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select Bussiness Line'),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  businesslineError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),

            SizedBox(height: 10,),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Submit'),
                onPressed: buttondisable ? null : handleSubmit,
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
          ],
        ),
      ),
    );
  }
}
