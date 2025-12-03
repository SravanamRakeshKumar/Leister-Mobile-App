import 'package:flutter/material.dart';
import 'package:leister_app/Assigned_lead/Assigned_Leads.dart';
import 'package:leister_app/DBServices/AssignLeadService.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/UnassignedLeadService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
class LeadVerfication extends StatefulWidget {
  final String contactname;
  final String bpname;
  final String bpcode;
  final String state;
  final String region;
  final String leadId;
  final String City;
  final String status;
  final String reasonforstatus;
  final String AccDate;
  final String remark;
  const LeadVerfication({Key? key,
    required this.contactname,
    required this.bpname,
    required this.bpcode,
    required this.state,
    required this.region,
    required this.leadId,
    required this.City,
    required this.status,
    required this.reasonforstatus,
    required this.AccDate,
    required this.remark,
  })
      : super(key: key);
  @override
  _LeadAssignState createState() => _LeadAssignState();
}

class _LeadAssignState extends State<LeadVerfication> {
  String leadId='';
  @override
  void initState() {
    super.initState();
    leadId=widget.leadId;
    selectedRelevant=widget.status;
    print('------widget.reasonforstatus--${widget.reasonforstatus}');
    if(widget.status=="Unattended"||widget.status=="Attempt Made"||widget.status=="Future Opportunity") {

      reasonTextController.text =
      (widget.reasonforstatus != null &&
          widget.reasonforstatus.trim().isNotEmpty &&
          widget.reasonforstatus.trim().toLowerCase() != 'null')
          ? widget.reasonforstatus
          : '';
      dateController.text="";

    }
    else{
      reasonforstatus=widget.reasonforstatus;
      remarkController.text=widget.remark;
      dateController.text=widget.AccDate;


    }
    loadUserData();
  }
  String? salesPersonCode;
  String? bline;
  String? region;
  DateTime date = DateTime.now();
  String relevantError = "";
  String reasonError = "";
  String dateError="";
  String remarkError = "";
  String remark= "";
  String dateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController dateController = TextEditingController();
  void _showdatePicker() {
    showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(2000),
        lastDate: DateTime(2050))
        .then((value) => {
      setState(() {
        if (value != null) {
          date = value;
          dateFormat = DateFormat('dd-MM-yyyy').format(date);
          dateController.text = dateFormat;
          dateError="";
        }
      })
    });
  }
  final TextEditingController remarkController = TextEditingController();

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    region = prefs.getString('region') ?? '';
    fetchleadStatus();
    fetchReason(selectedRelevant!);

  }
  String? selectedRelevant ; // Make nullable
  List<Map<String, dynamic>> relevantItems = [];
  Future<void> fetchleadStatus( ) async {
    try {
      final response = await DropdownService.selectleadstatus();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          List<Map<String, dynamic>> fetchedStatus = data['value']
              .where((item) => item['StatusName'] != null)
              .map<Map<String, dynamic>>((item) => {
            "StatusName": item['StatusName'],
            "StatusCode": item['StatusCode']
          })
              .toList();

          // Ensure "Unattended" is included at the top if not already
          if (!fetchedStatus.any((item) => item['StatusCode'] == "Unattended")) {
            fetchedStatus.insert(0, {
              "StatusCode": "Unattended",
              "StatusName": "Unattended",
            });
          }

          setState(() {
            relevantItems = fetchedStatus;
            // relevantItems = "Unattended"; // Default selected value
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }


  // Error messages
  String notesError = "";
  String notes= "";
  TextEditingController notesController = TextEditingController();

  void handleSubmit() {
    bool hasError = false;

    // Validate status dropdown
    if (selectedRelevant == null || selectedRelevant == 'Select Status') {
      setState(() {
        relevantError = 'Please Select Status';
      });
      hasError = true;
    } else {
      setState(() {
        relevantError = '';
      });
    }

    // Validate reason (dropdown or custom input)
    if ((reasonforstatus == null || reasonforstatus!.isEmpty) &&
        reasonTextController.text.trim().isEmpty) {
      setState(() {
        reasonError = 'Please Select or Enter Reason';
      });
      hasError = true;
    } else {
      setState(() {
        reasonError = '';
      });
    }

    // Extra validations if status = Accepted
    if (selectedRelevant == 'Accepted') {
      if (remarkController.text.trim().isEmpty) {
        setState(() {
          remarkError = 'Please Enter Remark';
        });
        hasError = true;
      } else {
        setState(() {
          remarkError = '';
        });
      }

      if (dateController.text.trim().isEmpty) {
        setState(() {
          dateError = 'Please Select Date';
        });
        hasError = true;
      } else {
        setState(() {
          dateError = '';
        });
      }
    } else {
      // Clear remark/date errors if not required
      setState(() {
        remarkError = '';
        dateError = '';
      });
    }

    // ✅ Only proceed if no errors
    if (!hasError) {
      if (selectedRelevant == "Accepted") {
        handleAdd1();   // Accepted case
      } else {
        handleAdd();  // Other cases
      }
    }
  }
  String _responseMessage = "";
  String responseMessage = "";
  bool buttondisable = false;
  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });

    try {

      final status = (selectedRelevant != null && selectedRelevant!.isNotEmpty)
          ? selectedRelevant
          : reasonTextController.text.trim();

      final reason = reasonforstatus ?? reasonTextController.text.trim();

String fromDate="";
String accpetedRemark="";

      Map<String, dynamic> data = {
        "status": status,
        "reason": reason,
        "fromDate":fromDate,
        "accpetedRemark":accpetedRemark


      };
      print("Submitting Data: $data");

      final response = await AssignLeadService.addleadassigned(leadId, status!, reason,fromDate,accpetedRemark, data);
      if (response.statusCode == 200) {
        handleAssignLeadNotification(leadId);
      } else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Lead not Fount";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending lead: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  Future<void> handleAdd1() async {
    setState(() {
      buttondisable = true;
    });

    try {
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(dateController.text);
      String fromDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      final status = (selectedRelevant != null && selectedRelevant!.isNotEmpty)
          ? selectedRelevant
          : reasonTextController.text.trim();

      final reason = reasonforstatus ?? reasonTextController.text.trim();
      final accpetedRemark = remarkController.text.trim();

      Map<String, dynamic> data = {
        "status": status,
        "reason": reason,
        "fromDate":fromDate,
        "accpetedRemark ":accpetedRemark

      };
      print("Submitting Data: $data");

      final response = await AssignLeadService.addleadassigned(leadId, status!, reason,fromDate,accpetedRemark, data);
      if (response.statusCode == 200) {
        handleAssignLeadNotification1(leadId);
      } else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Lead not Fount";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending lead: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  Future<void> handleAssignLeadNotification(leadId) async {
    try {
      final status = (selectedRelevant != null && selectedRelevant!.isNotEmpty)
          ? selectedRelevant
          : reasonTextController.text.trim();

      final reason = reasonforstatus ?? reasonTextController.text.trim();
      Map<String, dynamic> data = {
        "status":status,
        "reason":reason,
      };
      print('-------lead Assign Data-----$data');
      final response = await AssignLeadService.selectAssignLeadNotification(leadId, data);
      if (response.statusCode == 200) {
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to assign lead.";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending assign lead: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  Future<void> handleAssignLeadNotification1(leadId) async {
    try {

      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(dateController.text);
      String fromDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      final status = (selectedRelevant != null && selectedRelevant!.isNotEmpty)
          ? selectedRelevant
          : reasonTextController.text.trim();

      final reason = reasonforstatus ?? reasonTextController.text.trim();
      final accpetedRemark = remarkController.text.trim();

      Map<String, dynamic> data = {
        "status": status,
        "reason": reason,
        "acceptedDate":fromDate,
        "acceptedRemarks":accpetedRemark

      };
      print('-------lead Assign Data-----$data');
      final response = await AssignLeadService.selectAssignLeadNotification(leadId, data);
      if (response.statusCode == 200) {
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to send assign lead.";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending assign lead: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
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
            "Lead status has been updated successfully!",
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
                      builder: (context) => AssignedLead()),
                );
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
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void LeadAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Error'),
          content: Text(
            'Lead not found',
            style: TextStyle(
              color: Colors.black,
              fontSize: 15, // Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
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


  String? reasonforstatus;
  Future<void> fetchReason(String selectedRelevant) async {
    try {
      final response = await UnassignLeadService.selectReasonforstatus(selectedRelevant);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List reasons = data['value']; // 👈 Correctly access the list

        setState(() {
          reasonforstatusItems = reasons.map<Map<String, String>>((item) => {
            "Code": item['Code'],
            "Status": item['Status'],
            "Name": item['Name'],
          }).toList();
        });
      }
    } catch (error) {
      print('Error fetching reasons: $error');
    }
  }

  TextEditingController reasonTextController = TextEditingController();

  List<Map<String, String>> reasonforstatusItems = [
  ];

  bool showTextReasonField(String? status) {
    return status == 'Unattended'||status == 'Attempt Made'||status == 'Future Opportunity'  ;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (context) => AssignedLead()),
          );
          return false; // Prevent the default back button action
        },
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xffB40028),
              title: const Text(
                'Lead Verification',
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                color: Colors.white,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => AssignedLead()),
                  );
                },
              ),
            ),
            backgroundColor: const Color(0xffF0F1F5),
            body: SingleChildScrollView( // Add scrollable functionality
                child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16.0, top:10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${widget.bpname}"
                                      // " (${widget.bpcode})"
                                          "",
                                      style: TextStyle(
                                        color: Color(0xffB40028),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.fromLTRB(0, 0, 15, 0),
                                    child:

                                    Text(
                                      leadId,
                                      textAlign: TextAlign.end,                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(color: Colors.grey, thickness: 1),
                            Padding(
                              padding:
                              const EdgeInsets.only(left: 10.0, right: 10.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.contactname,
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
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.region,
                                              // "5635232",
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Region",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                        // SizedBox(height: 10),
                                        // Column(
                                        //   crossAxisAlignment:
                                        //   CrossAxisAlignment.start,
                                        //   children: [
                                        //     Text(
                                        //       widget.City,
                                        //       style: TextStyle(
                                        //         color: Colors.black,
                                        //         fontSize: 15,
                                        //       ),
                                        //     ),
                                        //     Text(
                                        //       "City",
                                        //       style: TextStyle(
                                        //         color: Colors.grey,
                                        //         fontSize: 15,
                                        //       ),
                                        //     ),
                                        //   ],
                                        // ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.bpcode,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Code",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                        // SizedBox(height: 10),
                                        // Column(
                                        //   crossAxisAlignment:
                                        //   CrossAxisAlignment.start,
                                        //   children: [
                                        //     Text(
                                        //       "",
                                        //       style: TextStyle(
                                        //         color: Colors.black,
                                        //         fontSize: 15,
                                        //       ),
                                        //     ),
                                        //     Text(
                                        //       "",
                                        //       style: TextStyle(
                                        //         color: Colors.grey,
                                        //         fontSize: 15,
                                        //       ),
                                        //     ),
                                        //   ],
                                        // ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 35),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      text:
                                      'Select Status', // Default style applied here
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                      children: [
                                        TextSpan(
                                          text:
                                          ' *', // Different style for the asterisk
                                          style: TextStyle(
                                            fontSize: 15,
                                            color:
                                            Colors.red, // Make the asterisk red
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  // Container(
                                  //   width: double.infinity,
                                  //   decoration: BoxDecoration(
                                  //     borderRadius: BorderRadius.circular(10.0),
                                  //     color: Color(0xffE1E2E3),
                                  //   ),
                                  //   child: DropdownButtonFormField<String>(
                                  //     value: selectedRelevant,
                                  //     onChanged: (String? newValue) {
                                  //       setState(() {
                                  //         selectedRelevant = newValue;
                                  //         relevantError = "";
                                  //         reasonforstatus = null;
                                  //         reasonTextController.clear();
                                  //       });
                                  //
                                  //       // ✅ Pass newValue directly, not selectedRelevant
                                  //       if (newValue == 'Accepted' || newValue == 'Rejected') {
                                  //         fetchReason(newValue!);
                                  //       }
                                  //     },
                                  //
                                  //     decoration: InputDecoration(
                                  //       border: InputBorder.none,
                                  //       contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  //     ),
                                  //     icon: Align(
                                  //       alignment: Alignment.bottomCenter,
                                  //       child: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                                  //     ),
                                  //     isExpanded: true,
                                  //     items: relevantItems.map((item) {
                                  //       return DropdownMenuItem<String>(
                                  //         value: item,
                                  //         child: Container(
                                  //           width: double.infinity,
                                  //           child: Text(
                                  //             item,
                                  //             overflow: TextOverflow.ellipsis,
                                  //           ),
                                  //         ),
                                  //       );
                                  //     }).toList(),
                                  //     hint: Text('Select Status',style: TextStyle(
                                  //       color: Colors.grey,
                                  //     ),),
                                  //   ),
                                  // ),
                                  Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10.0),
                                        color: Color(
                                            0xffE1E2E3), // Gray background color for the container
                                      ),
                                      child:
                                      DropdownButtonFormField<String>(
                                        value: selectedRelevant,
                                        onChanged: (String? newValue) {
                                          setState(() {
                                            selectedRelevant = newValue;
                                            relevantError = "";
                                            reasonforstatus = null;
                                            reasonTextController.clear();
                                            dateController.clear();

                                          });
                                          fetchReason(newValue!);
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
                                        items: relevantItems.map<DropdownMenuItem<String>>((Map<String, dynamic> item) {
                                          return DropdownMenuItem<String>(
                                            value: item['StatusCode'].toString(), // Convert to String
                                            child: Text(item['StatusName'] ?? ''),
                                          );
                                        }).toList(),
                                        hint: Text('Select Status'),
                                      )

                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: 10), // Add left margin
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Text(
                                        relevantError, // Display error message
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.red,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      text: 'Reason', // Default style applied here
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                      children: [
                                        TextSpan(text: ' *',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color:
                                            Colors.red, // Make the asterisk red
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  showTextReasonField(selectedRelevant)
                                      ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextFormField(
                                        controller: reasonTextController,
                                        onChanged: (value) {
                                          if (value.trim().isNotEmpty) {
                                            setState(() {
                                              reasonforstatus = null; // optional: clear dropdown if typing
                                              reasonError = ""; // ✅ clear the error when text is entered
                                            });
                                          }
                                        },
                                        cursorColor: Color(0xffB40028),
                                        decoration: InputDecoration(
                                          hintText: "Enter reason",
                                          filled: true,
                                          fillColor: Color(0xffE1E2E3),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(10.0),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        ),
                                      ),

                                    ],
                                  )
                                      : Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10.0),
                                      color: Color(0xffE1E2E3),
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      value: reasonforstatus,
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          reasonforstatus = newValue;
                                          reasonError = "";
                                          dateController.text="";
                                        });
                                      },
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      ),
                                      icon: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                                      ),
                                      isExpanded: true,
                                      items: reasonforstatusItems.map((item) {
                                        return DropdownMenuItem<String>(
                                          value: item['Code'],
                                          child: Text(item['Code'] ?? '', overflow: TextOverflow.ellipsis),
                                        );

                                      }).toList(),
                                      hint: Text('Select Reason'),
                                    ),
                                  ),

                                  Padding(
                                    padding: EdgeInsets.only(left: 10), // Add left margin
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Text(
                                        reasonError, // Display error message
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.red,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                  ),
                                  if(selectedRelevant == "Accepted")...[
                                    Text.rich(
                                      TextSpan(
                                        text: 'Date', // Default style applied here
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.black,
                                          fontFamily: 'Poppins',
                                        ),
                                        children: [
                                          TextSpan(text: ' *',
                                            style: TextStyle(
                                              fontSize: 15,
                                              color:
                                              Colors.red, // Make the asterisk red
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Theme(
                                      data: ThemeData(
                                        textSelectionTheme: TextSelectionThemeData(
                                          cursorColor: Color(0xffB40028), // Cursor color
                                        ),
                                      ),
                                      child:SizedBox(
                                        height: 53.0, // TextField height
                                        child: TextField(
                                          controller: dateController,
                                          readOnly: true,
                                          onTap:_showdatePicker,
                                          decoration: InputDecoration(
                                            labelStyle: TextStyle(color: Colors.black54), // Optional label style
                                            hintText: "Select Date", // Placeholder text
                                            hintStyle: TextStyle(color: Colors.black45), // Optional: hint text style
                                            contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide.none,
                                              borderRadius: BorderRadius.circular(10.0),
                                            ),
                                            filled: true,
                                            fillColor: Color(0xffE1E2E3),
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                Icons.calendar_month_outlined,
                                                size: 20,
                                                color: Color(0xffB40028),
                                              ),
                                              onPressed: _showdatePicker,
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
                                    Align(
                                      alignment: Alignment.topLeft,
                                      child:     Text.rich(
                                        TextSpan(
                                          text: 'Remark', // Default style applied here
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Colors.black,
                                            fontFamily: 'Poppins',
                                          ),
                                          children: [
                                            TextSpan(text: ' *',
                                              style: TextStyle(
                                                fontSize: 15,
                                                color:
                                                Colors.red, // Make the asterisk red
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
                                              controller: remarkController,
                                              onChanged: (value) {
                                                setState(() {
                                                  remark = value;
                                                  remarkError = '';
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
                                          remarkError, // Display error message
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.red,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],

                                  SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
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
                                  SizedBox(height: 24),
                                ],
                              ),
                            )
                          ]),
                    )))));
  }
}
