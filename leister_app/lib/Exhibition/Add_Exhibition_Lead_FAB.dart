import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Exhibition/ExhibitionDetails.dart';
import 'package:leister_app/Exhibition/ImageScan.dart';
import 'package:flutter/services.dart';
import 'package:leister_app/DBServices/ExhibitionService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DBServices/ServiceLayerService/DropdownService.dart';
import 'Exhibition.dart';

class ExhibitionFab extends StatefulWidget {
  final String exhibitionId;
  final String scannedText;
  final Map<String, dynamic>? structuredData;
  const ExhibitionFab({
    Key? key,
    required this.exhibitionId,
    required this.scannedText,
    this.structuredData,
  }) : super(key: key);

  @override
  _ExhibitionFabState createState() => _ExhibitionFabState();
}

class _ExhibitionFabState extends State<ExhibitionFab> {
  String exhibitionId = "";
  String companyname = '';
  String mobileno = '';
  String email = '';
  String contactPerson = '';
  String address = '';
  String street = '';
  String city = '';
  String pincode = '';
  String phoneNo = '';
  String remark = '';
  String contactmobile = '';
  String contacttitle = '';
  String contactemail = '';
  String address2 = '';
  String requirements = '';
  //Error
  String blineError = '';
  String remarkError = '';
  String requirementsError = '';
  String regionError = '';

  //Fielkd Controller
  TextEditingController companynameController = TextEditingController();
  TextEditingController mobilenoController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactPersonController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController pincodeController = TextEditingController();
  TextEditingController phoneNoController = TextEditingController();
  TextEditingController remarkController = TextEditingController();
  TextEditingController requirementssController = TextEditingController();
  String responseMessage = '';
  String? cardCode;
  List<String> blinedata = [];
  List<String> groupNameData = [];
  String? salesPersonCode;
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    blinedata = prefs.getStringList('blinedata') ?? [];
    groupNameData = prefs.getStringList('groupNameData') ?? [];
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    fetchRegion();
    fetchBussinessLine();
  }

  TextEditingController newsource2Controller = TextEditingController();
  String newsource2 = '';

  String? selectedRegionOption;
  List<Map<String, dynamic>> regionOptions = [];
  Future<void> fetchRegion() async {
    try {
      final response = await DropdownService.selectregion();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            regionOptions = [
              ...data['value']
                  .map<Map<String, dynamic>>(
                      (item) => {"Code": item['Code'], "Name": item['Name']})
                  .toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  String? businessline;
  List<Map<String, dynamic>> businesslineItems = [];
  Future<void> fetchBussinessLine() async {
    try {
      final response = await DropdownService.selectbline();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            businesslineItems = [
              ...data['value']
                  .map<Map<String, dynamic>>((item) =>
              {"Bline": item['Bline'], "Bline": item['Bline']})
                  .toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  bool buttondisable = false;
  void initState() {
    super.initState();
    exhibitionId = widget.exhibitionId;
    print('-----exhibitionId----${exhibitionId}');
    getSessionId();
    // print('---------------------- structuredData ----------------------');
    // print(widget.structuredData);
    // print('------------------------------------------------------------');
    print(
        '---------------------- structuredData in ExhibitionFab ----------------------');
    print(widget.structuredData);
    print(
        '-----------------------------------------------------------------------------');

    final data = widget.structuredData;
    print('---------------------- data ----------------------');
    print(data);
    if (data != null) {
      // Extract with null checks and fallbacks
      companyname = data['company'] ?? '';
      mobileno = data['mobile'] ?? '';
      phoneNo = data['phone'] ?? '';
      email = data['email'] ?? '';
      address = data['address'] ?? '';
      city = data['city'] ?? '';
      pincode = data['pincode'] ?? '';
      contactPerson = data['name'] ?? '';
      companynameController.text = companyname;
      mobilenoController.text = mobileno;
      emailController.text = email;
      contactPersonController.text = contactPerson;
      addressController.text = address;
      cityController.text = city;
      phoneNoController.text = phoneNo;
      pincodeController.text = pincode;
    }
  }

  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });
    try {
      final data = {
        "companyName": companyname,
        "address": address,
        "city": city,
        "expoId": widget.exhibitionId,
        "pinCode": pincode,
        "region": selectedRegionOption,
        "contactPerson": contactPerson,
        "phoneNo": phoneNo,
        "mobileNo": mobileno,
        "email": email,
        "bline": businessline,
        "requirement": requirements,
        "remarks": remark,
        "salespersonCode": "",
        "salespersonName": "",
        "source1": "",
        "source2": "",
        "leadId": "",
        // "fcmToken": "",
        "isAssigned": "",
        "reason": "",
        "status": "",
        "isConverted": ""
      };
      print(
          'Add data=========================================================: $data');
      final response =
      await ExpoService.addExhibitionToPortal(widget.exhibitionId, data);
      print(
          'Add data==============widget.exhibitionId===========================================:${widget.exhibitionId} ');
      if (response.statusCode == 200) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Success!'),
              content: Text('Exhibition added successfully.'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => Exhibition(
                          // OutstandingId: cardCode,
                          // customername: cardName,
                        ),
                      ),
                    );
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        // Handle failure (e.g., show an error message)
      }
    } catch (error) {
      // Handle any errors during the API call
      print('Error: $error');
    } finally {
      setState(() {
        buttondisable = false;
      });
    }
  }
  // void onTab() {
  //   Navigator.of(context).pop(); // Close current screen
  //   Navigator.pushAndRemoveUntil(
  //     context,
  //     MaterialPageRoute(builder: (context) => DashboardScreen()),
  //         (Route<dynamic> route) => false, // Remove previous routes
  //   );
  // }

  void handleSubmit() {
    setState(() {
      if (remarkController.text.isEmpty) {
        requirementsError = 'Please Enter Requirement';
      } else {
        requirementsError = '';
      }
      if (remarkController.text.isEmpty) {
        remarkError = 'Please Enter Remark';
      } else {
        remarkError = '';
      }
      if (selectedRegionOption == null) {
        regionError = 'Please Select Region';
      }
      if (businessline == null) {
        blineError = 'Please Select B-Line';
      }
    });

    if (requirementsError.isEmpty &&
        regionError != null &&
        blineError != null &&
        remarkError.isEmpty) {
      handleAdd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => Exhibition()),
          );
          return false;
        },
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: Color(0xffB40028),
              title: Text(
                'Add Exhibition Lead',
                style: TextStyle(
                  fontSize: 22,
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
                      builder: (context) =>  ExhibitionDetails(exhibitionId: widget.exhibitionId),
                    ),
                  );
                },
              ),
            ),
            backgroundColor: Colors.white,
            body: ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 20,
                ),
                children: [
                  SizedBox(
                    height: 45,
                    child: ElevatedButton(
                      child: Text(' Upload Scan Business Card'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => Imagescan(exhibitionId: exhibitionId),
                          ),
                        );

                      },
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
                  if (widget.scannedText.isNotEmpty) ...[
                    Card(
                      elevation: 3,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Scanned Text",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                IconButton(
                                  icon:
                                  Icon(Icons.copy, color: Colors.grey[700]),
                                  tooltip: 'Copy full text',
                                  onPressed: () {
                                    if (widget.scannedText.isNotEmpty) {
                                      Clipboard.setData(ClipboardData(
                                          text: widget.scannedText));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Full text copied to clipboard!'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: widget.scannedText.isNotEmpty
                                  ? SelectableText(
                                widget.scannedText,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Poppins',
                                ),
                              )
                                  : Text(
                                "No scanned text available.",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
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
                        text: 'Company Name', // Default style applied here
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
                          cursorColor: Color(0xffB40028),

                          /// Change cursor color to green
                        )),
                    child: SizedBox(
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: companynameController,
                            onChanged: (value) {
                              setState(() {
                                companyname = value;
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        text: 'Address', // Default style applied here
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
                          cursorColor: Color(0xffB40028),

                          /// Change cursor color to green
                        )),
                    child: SizedBox(
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: addressController,
                            onChanged: (value) {
                              setState(() {
                                address = value;
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        text: 'City', // Default style applied here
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
                          cursorColor: Color(0xffB40028),
                        )),
                    child: SizedBox(
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: cityController,
                            onChanged: (value) {
                              setState(() {
                                city = value;
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        text: 'Pincode', // Default style applied here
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
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: pincodeController,
                            onChanged: (value) {
                              setState(() {
                                pincode = value;
                              });
                            },
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter
                                  .digitsOnly, // allow only digits
                              LengthLimitingTextInputFormatter(
                                  6), // limit to 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        text: 'Region', // Default style applied here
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
                      value: selectedRegionOption,
                      // Store selected SegmentCode
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedRegionOption = newValue;
                          regionError = '';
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
                      items: regionOptions.map((Map<String, dynamic> item) {
                        return DropdownMenuItem<String>(
                          value: item['Name'], // Use SegmentCode (int)
                          child:
                          Text(item['Name'] ?? ''), // Display SegmentName
                        );
                      }).toList(),
                      hint: Text(
                        'Select Region',
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10), // Add left margin
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        regionError, // Display error message
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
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
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Theme(
                    data: ThemeData(
                        textSelectionTheme: TextSelectionThemeData(
                          cursorColor: Color(0xffB40028),
                        )),
                    child: SizedBox(
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: contactPersonController,
                            onChanged: (value) {
                              setState(() {
                                contactPerson = value;
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text.rich(
                      TextSpan(
                        text: 'Phone No', // Default style applied here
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
                            controller: phoneNoController,
                            onChanged: (value) {
                              setState(() {
                                phoneNo = value;
                              });
                            },
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter
                                  .digitsOnly, // allow only digits
                              LengthLimitingTextInputFormatter(
                                  10), // limit to 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                    height: 10,
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text.rich(
                      TextSpan(
                        text: 'Mobile No', // Default style applied here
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
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: mobilenoController,
                            onChanged: (value) {
                              setState(() {
                                mobileno = value;
                              });
                            },
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter
                                  .digitsOnly, // allow only digits
                              LengthLimitingTextInputFormatter(
                                  10), // limit to 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        text: 'Email ID', // Default style applied here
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
                          cursorColor: Color(0xffB40028),
                        )),
                    child: SizedBox(
                      height: 75.0, // Adjust the height of TextField
                      child: Column(
                        // Use a column to have multiple children
                        children: [
                          TextField(
                            controller: emailController,
                            onChanged: (value) {
                              setState(() {
                                email = value;
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                  // SizedBox(height: 5,),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text.rich(
                      TextSpan(
                        text: 'B-Line', // Default style applied here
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
                      value: businessline,
                      onChanged: (String? newValue) {
                        setState(() {
                          businessline = newValue;
                          blineError = "";
                        });
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(Icons.arrow_drop_down,
                          color: Color(0xffB40028), size: 30),
                      items: businesslineItems.map((Map<String, dynamic> item) {
                        return DropdownMenuItem<String>(
                          value: item['Bline'] ?? '',
                          child: Text(item['Bline'] ?? ''),
                        );
                      }).toList(),
                      hint: Text('Select B-Line'),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10), // Add left margin
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        blineError, // Display error message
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
                        text: 'Requirement', // Default style applied here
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
                          cursorColor:
                          Color(0xffB40028), // Change cursor color to green
                        )),
                    child: SizedBox(
                      height: 53.0, // Adjust the height of TextField
                      child: Column(
                        children: [
                          TextField(
                            controller: requirementssController,
                            onChanged: (value) {
                              setState(() {
                                requirements = value;
                                requirementsError = "";
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        requirementsError, // Display error message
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
                        text: 'Remarks', // Default style applied here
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
                          cursorColor:
                          Color(0xffB40028), // Change cursor color to green
                        )),
                    child: SizedBox(
                      height: 53.0, // Adjust the height of TextField
                      child: Column(
                        children: [
                          TextField(
                            controller: remarkController,
                            onChanged: (value) {
                              setState(() {
                                remark = value;
                                remarkError = "";
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding:
                              EdgeInsets.only(left: 10, right: 10),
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
                        remarkError, // Display error message
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  SizedBox(
                    height: 45,
                    child: ElevatedButton(
                      child: Text('Submit'),
                      onPressed: buttondisable ? null : handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        buttondisable ? Colors.grey : Color(0xffB40028),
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
                ])));
  }
}
