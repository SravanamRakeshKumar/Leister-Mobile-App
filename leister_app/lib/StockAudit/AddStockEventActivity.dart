import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/StockAudit/StockEvent.dart';
import 'package:leister_app/StockAudit/StockEventActivity.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DBServices/ServiceLayerService/DropdownService.dart';
import '../DBServices/StockService.dart';

class AddEventActivity extends StatefulWidget {

  final String itemNo;
  final String itemDescription;
  final String name;
  final String description;
  final String stockid, enddate;
  AddEventActivity({
    required this.itemNo,
    required this.itemDescription,
    required this.name,
    required this.description,
    required this.stockid,
    required this.enddate
  });

  @override
  _AddEventActivityState createState() => _AddEventActivityState();
}

class _AddEventActivityState extends State<AddEventActivity> {


  @override
  void initState() {
    super.initState();
    fetchWarehouse();

    loadUserData();

  }
  String? cardCode;
  String? bline;
  String? region;
  String? salesPersonCode;
  String? name ;
  List<String> blinedata = [];
  List<String> groupNameData = [];
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    name =prefs.getString('name')?? '';
    print('name------------------------------------: $name');
    cardCode = prefs.getString('CardCode') ?? '';
    blinedata = prefs.getStringList('blinedata') ?? [];
    print('-----blineData----$blinedata');

    groupNameData = prefs.getStringList('groupNameData') ?? [];
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';

  }

  String? selectWarehouse; // Selected warehouse code (String)
  List<Map<String, dynamic>> warehouseItems = []; // List of warehouse items

  Future<void> fetchWarehouse() async {
    try {
      final response = await DropdownService.selectwarehouse();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            warehouseItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "Code": item['WhsCode'], // 'WhsCode' as String
                "Name": item['WhsName'] ?? '' // Ensure 'WhsName' is non-null
              }).toList()
            ];
          });
        }
      } else {
        print('Failed to fetch warehouses: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  //field
  String rackNumber='';
  String stock='';
  //Error
  String rackNumberError = '';
  String stockError='';
  String warehouseError = '';
  void handleSubmit() {
    setState(() {
      if (selectWarehouse == null) {
        warehouseError = 'Please Select Warehouse';
      } else {
        warehouseError = '';
      }
      if (rackNumberController.text.isEmpty) {
        rackNumberError = 'Please Enter Rack Number';
      } else {
        rackNumberError = '';
      }
      if (stockController.text.isEmpty) {
        stockError = 'Please Enter Stock';
      } else {
        stockError = '';
      }



    });
    if (warehouseError !=null &&
        rackNumberError.isEmpty &&
        stockError.isEmpty) {
      handleAdd();
    }
  }

  String determineStatus(String enddate) {
    DateTime today = DateTime.now();
    DateTime parsedEndDate = DateFormat("yyyy-MM-dd").parse(enddate);

    return parsedEndDate.isBefore(today) ? "N" : "Y";
  }
  String _responseMessage = "";
  bool buttondisable = false;
  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });
    try {
      final data = {
        "userId": cardCode,
        "stockEventId":widget.itemNo,
        "stockeventitemsid":widget.stockid,
        "stockeventitemName":widget.name,
        "warehouseid": selectWarehouse,
        "rackno":rackNumber,
        "stock":stock,
        "stockusername":name,
        "status":  determineStatus(widget.enddate),
        "stockeventitemDescription": widget.description,
        // "groupName":groupNameData,
        // "bline":blinedata,
        "itemDescription":widget.itemDescription,
        "createdSalespersoncode": salesPersonCode,
        "createdCostcenter": cardCode,
      };
      print("Stock---------,${data}");
      final response = await StockService.AddStockActivity(widget.stockid, data);

      if (response.statusCode == 200) {
        if (kDebugMode) {
        }
        showCustomDialog();
      }
      else {
        setState(() {
          _responseMessage = jsonDecode(response.body)['message'];
        });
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
    }}

  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Stock added successfully!',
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
                    builder: (context) => StockEventActivity(itemNo: widget.itemNo,
                      itemDescription: widget.itemDescription, name: widget.name,
                      description: widget.description, stockid: widget.stockid, enddate: widget.enddate,),
                  ),
                );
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
  //Fielkd Controller
  TextEditingController rackNumberController = TextEditingController();
  TextEditingController stockController = TextEditingController();


  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>StockEventActivity(itemNo: widget.itemNo, itemDescription: widget.itemDescription, name: widget.name,
              description: widget.description, stockid: widget.stockid,enddate: widget.enddate,)
          ),
        );
        return false; // Prevent the default back button action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Add Stock Event Activity',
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
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => StockEventActivity(itemNo: widget.itemNo, itemDescription: widget.itemDescription,
                    name: widget.name, description: widget.description, stockid: widget.stockid,enddate: widget.enddate,),
                ),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body:
        ListView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              child: Container(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 4, // Adjust the elevation value (default is 2.0)
                    padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: Color(0xffB40028), // Set the border color
                        width: 2, // Set the border width
                      ),
                    ),
                  ),
                  onPressed: () {
                    // Handle button press if needed
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              '${widget.name} - (${widget.description})',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Color(0xffB40028),
                              ),
                            ),
                            SizedBox(height: 5), // Add spacing between the lines
                            Text(
                              '${widget.itemNo}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Color(0xffB40028),
                              ),
                            ),
                            SizedBox(height: 5), // Add spacing between the lines
                            Text(
                              '${widget.itemDescription}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Color(0xffB40028),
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

            SizedBox(height: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                SizedBox(
                  height: 15,
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: Text.rich(
                    TextSpan(
                      text: 'Warehouse',// Default style applied here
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
                    value: selectWarehouse, // Selected WhsCode (String)
                    onChanged: (String? newValue) {
                      setState(() {
                        selectWarehouse = newValue;
                        warehouseError = ''; // Clear error message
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
                    items: warehouseItems.map((Map<String, dynamic> item) {
                      return DropdownMenuItem<String>(
                        value: item['Code'], // Set WhsCode as value
                        child: Text(item['Name'] ?? ''), // Display WhsName
                      );
                    }).toList(),
                    hint: Text(
                      'Select Warehouse',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 10), // Add left margin
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      warehouseError, // Use warehouseError for this dropdown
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
                      text: 'Rack Number',// Default style applied here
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
                        cursorColor: Color(0xffB40028),// Change cursor color to green
                      )
                  ),
                  child: SizedBox(
                    height: 75.0, // Adjust the height of TextField
                    child: Column( // Use a column to have multiple children
                      children: [
                        TextField(
                          controller: rackNumberController,
                          onChanged: (value) {
                            setState(() {
                              rackNumber=value;
                              rackNumberError = '';
                            });
                          },

                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.only(left: 10, right: 10),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(10.0), // Adjust border radius here
                            ),
                            fillColor: Color(0xffE1E2E3), // Gray fill color
                            filled: true,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 10), // Add left margin
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              rackNumberError, // Display error message
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red,
                                fontFamily: 'Poppins',
                              ),
                            ),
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
                      text: 'Stock',// Default style applied here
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
                        cursorColor: Color(0xffB40028),// Change cursor color to green
                      )
                  ),
                  child: SizedBox(
                    height: 75.0, // Adjust the height of TextField
                    child: Column( // Use a column to have multiple children
                      children: [
                        TextField(
                          controller: stockController,
                          onChanged: (value) {
                            setState(() {
                              stock=value;
                              stockError = '';
                            });
                          },
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(6), // Limit to 10 characters
                            FilteringTextInputFormatter.digitsOnly, // Allow only digits
                          ],
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.only(left: 10, right: 10),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(10.0), // Adjust border radius here
                            ),
                            fillColor: Color(0xffE1E2E3), // Gray fill color
                            filled: true,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 10), // Add left margin
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              stockError, // Display error message
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space between buttons
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20), // Spacing between buttons
                        child: ElevatedButton(
                          onPressed: buttondisable ? null : handleSubmit,
                          child: Text('Add'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                            foregroundColor: Colors.white,
                            textStyle: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                            padding: EdgeInsets.symmetric(vertical: 13), // Ensures consistent height
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20), // Spacing between buttons
                        child: ElevatedButton(
                          onPressed:  () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => Stockevent(
                                  // OutstandingId: cardCode,
                                  // customername: cardName,
                                ),
                              ),
                            ); // Navigate back to RaiseTicket and remove previous routes
                          },
                          child: Text('Cancel'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white, // Background color for Cancel button
                            foregroundColor: Colors.black,
                            textStyle: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                            padding: EdgeInsets.symmetric(vertical: 13), // Ensures consistent height
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(10)), // Border radius
                              side: BorderSide(
                                color: Color(0xFFB40028), // Border color
                                width: 2, // Border width
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),

          ],
        ),

      ),
    );
  }
}

