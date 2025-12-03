import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BusinessPartnerService.dart';
import 'package:flutter/foundation.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesopportunityLeadBPTab.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesopportunityLeadBPTab.dart';
import 'package:intl/intl.dart';

class SalesOpportunityLeadBPInformationTab extends StatefulWidget {
  final String OutstandingId;
  final String customername;
  final String salesOpportunityremark;
  final String application;
  final String product;
  final String contactPersonName;
  final String salespersonName;
  final String startDate;
  final String endDate;
  final String salesOpportunity;
  final String industry;
  final String remarks;
  final String opportunityId;
  const SalesOpportunityLeadBPInformationTab({Key? key,
    required this.OutstandingId,
    required this.customername,
    required this.salesOpportunityremark,
    required this.contactPersonName,
    required this.product,
    required this.application,
    required this.salespersonName,
    required this.startDate,
    required this.endDate,
    required this.salesOpportunity,
    required this.industry,
    required this.remarks,
    required this.opportunityId,
  })
      : super(key: key);


  @override
  _SalesOpportunityLeadBPInformationTabState createState() => _SalesOpportunityLeadBPInformationTabState();
}
TextEditingController notesController = TextEditingController();
class _SalesOpportunityLeadBPInformationTabState extends State<SalesOpportunityLeadBPInformationTab> {
  void showAddEventModal(BuildContext context) {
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
                'Select Any Action',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffB40028),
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
                        crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                        children: [
                          IconButton(
                            icon: const Icon(Icons.file_copy_rounded,size: 30),
                            color: Color(0xffB40028),
                            onPressed: () {

                            },
                          ),
                          SizedBox(height: 5), // Add spacing between the icon and text
                          Text(
                            'Activity',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                            textAlign: TextAlign.center, // Ensure text is aligned to the center
                          ),
                        ],
                      ),
                      // Second Action
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center, // Align icon and text in the center of the column
                        crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                        children: [
                          IconButton(
                            icon: FaIcon(FontAwesomeIcons.shoppingCart,
                              size: 20,
                              color:Color(0xffB40028),
                            ),
                            onPressed: (){},
                          ),
                          SizedBox(height: 5), // Add spacing between the icon and text
                          Text(
                            'Sales Opportunity',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                            textAlign: TextAlign.center, // Ensure text is aligned to the center
                          ),
                        ],
                      ),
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
  TextEditingController remarkController = TextEditingController();
  String remarkError = '';
  String remark='';
  String dateError = '';

  String responseMessage = "";
  late String cardCode;
  late String opportunityId;
  late String cardName;
  DateTime todate = DateTime.now();
  String todateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController todateController = TextEditingController();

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
  }  @override
  void initState() {
    super.initState();
    cardCode = widget.OutstandingId;
    opportunityId = widget.opportunityId;
    cardName = widget.customername;
    remark = widget.salesOpportunityremark?.trim().isNotEmpty == true
        ? widget.salesOpportunityremark!
        : '';
    print('********todate****${todateController.text}');

    // Set the controller text
    remarkController.text = remark;


  }

  // void getSessionId() async {
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   sessionId = prefs.getString('sessionId');
  //   if (sessionId != null && sessionId!.isNotEmpty) {
  //     // selectData(sessionId);
  //   } else {
  //     setState(() {
  //       responseMessage = "Session ID is not available";
  //     });
  //   }
  // }
  bool isLoading = true;
  List<Map<String, dynamic>>  InformationDate = [];

  void handleSubmit() {
    setState(() {
      // Remark Validation
      if (remarkController.text.trim().isEmpty) {
        remarkError = 'Please Enter Remark';
      } else {
        remarkError = '';
      }

      // Date Validation
      if (todateController.text.isEmpty) {
        dateError = 'Please Select Predicted Close Date';
      } else {
        dateError = '';
      }
    });

    if (remarkError.isEmpty && dateError.isEmpty) {
      handleAdd(opportunityId);
    }
  }
  String _responseMessage = "";
  void Submit() {
    handleAdd( opportunityId);

  }
  bool buttondisable = false;
  Future<void> handleAdd(  opportunityId) async {
    setState(() {
      buttondisable = true;
    });
    try {
      final data = {
        "Remarks": remarkController.text,
        "PredictedClosingDate":todateController.text,
      };

      print("---------- Request Data ------------ $data");

      final response = await BusinessPartnerService.addRemark( opportunityId, data);
      print("---------- Response Status Code ------------ ${response.statusCode}");

      if (response.statusCode == 204 ) {
        if (kDebugMode) {
          print("Sales Opportunity Updated Successfully!");
        }
        showCustomDialog();
      } else {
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
          title: Text("Update Status"),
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
            'Sales Opportunity Remark and Predicted Closing Date updated successfully!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SalesOpportunityLeadBPTab(OutstandingId:cardCode, customername:cardName),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body:ListView(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0,10 ,0, 0),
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
                },
                child:
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Expanded( // Ensure text expands to occupy the row space
                      child: Text(
                        "$cardName ($cardCode)",
                        textAlign: TextAlign.center, // Center the text
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Color(0xffB40028),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
            child:
            Card(
              child: Container(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,                    elevation: 0,
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    // Handle button press if needed
                  },
                  child:
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10,),
                      Padding(
                        padding: const EdgeInsets.only(left: 23.0,),
                        child:
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.product,
                                        style: TextStyle(
                                          color:Color(0xffB40028),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opportunityId,
                                        style: TextStyle(
                                          color:Color(0xffB40028),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )

                                    ],
                                  ),],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10,),
                      Column(
                        children: [
                          Divider(
                            color: Color(0xffE7E9EE),
                            thickness: 2,
                            height: 0,
                          ),
                        ],
                      ),
                      SizedBox(height: 10,),
                      Padding(
                        padding: const EdgeInsets.only(left: 23.0,),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.salespersonName,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "Sales Person",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.contactPersonName,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "Contact Person",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.startDate,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "Start Date",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),

                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.application,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "Application",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10,)

                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          Theme(
            data: ThemeData(
              textSelectionTheme: TextSelectionThemeData(
                cursorColor: Color(0xffB40028), // Set cursor color
              ),
            ),
            child: SizedBox(
              height: 53.0, // Adjust TextField height
              child: TextField(
                controller: todateController,
                readOnly: true,
                onTap:_showtodatePicker,
                decoration: InputDecoration(
                  hintText: "Predicted Close",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xffB40028), width: 2),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.calendar_month_outlined,
                      size: 20,
                      color: Color(0xffB40028),
                    ),
                    onPressed: _showtodatePicker,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 10), // Add left margin
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                dateError, // Display error message
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          TextField(
            controller: remarkController,
            onChanged: (value) {
              setState(() {
                remark = value;
                remarkError = ''; // Clear error when user types
              });
            },
            maxLines: 3,
            cursorColor: Color(0xffB40028),
            decoration: InputDecoration(
              hintText: "Enter your remark here",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Color(0xffB40028), width: 2),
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
            width: double
                .infinity, // Full width of the parent container
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                    vertical: 12),
              ),
              onPressed: buttondisable ? null : handleSubmit,
              child: const Text(
                "Save",
                style: TextStyle(
                    fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );

  }
}

