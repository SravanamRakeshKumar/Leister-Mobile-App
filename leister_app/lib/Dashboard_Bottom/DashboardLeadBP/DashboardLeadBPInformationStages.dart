import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BusinessPartnerService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLead.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadBP/DashboardLeadBPInformationTab.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadBP/DashboardLeadBPTab.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadBP/DashboardLeadBpStagesTab.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class DashboardLeadBPInformationStages extends StatefulWidget {
  final String OutstandingId;
  final String customername;
  final String contactPerson;
  final String product;
  final String application;
  final String source1;
  final String source2;
  final String salesOpportunitystartdate;
  final String salesOpportunityremark;
  final String startDate;
  final String contactPersonName;
  final String salespersonName;
  final String endDate;
  final String salesOpportunity;
  final String industry;
  final String remarks;
  final String opportunityId;
  final String PredDate;
  const DashboardLeadBPInformationStages({Key? key,
    required this.OutstandingId,
    required this.customername,
    required this.contactPerson,
    required this.product,
    required this.application,
    required this.source1,
    required this.source2,
    required this.salesOpportunitystartdate,
    required this.salesOpportunityremark,
    required this.startDate,
    required this.contactPersonName,
    required this.salespersonName,
    required this.endDate,
    required this.salesOpportunity,
    required this.industry,
    required this.remarks,
    required this.opportunityId,
    required this.PredDate
  }) : super(key: key);

  @override
  _DashboardLeadBPInformationStagesState createState() => _DashboardLeadBPInformationStagesState();
}

class _DashboardLeadBPInformationStagesState extends State<DashboardLeadBPInformationStages> {
  String? selectedReason;
  List<Map<String, dynamic>>reasons = [];
  int? selectStage;
  List<Map<String, dynamic>> stages = [];
  DateTime? selectedDate; // Selected date
  String responseMessage = "";
  String opportunityId="";
  late String cardCode;
  late String cardName;
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fetchStages();


  }
  @override
  void initState() {
    super.initState();
    cardCode=widget.OutstandingId;
    cardName=widget.customername;
    opportunityId=widget.opportunityId;
    getSessionId();
    fetchReason();
    startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    startdateController.text = startdateFormat;

  }
  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController startdateController = TextEditingController();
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
          startdateController.text = startdateFormat;
        }
      })
    });
  }
  Future<void> fetchStages() async {
    try {
      final response = await DropdownService.selectStages();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            stages = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "StageCode": item['StageCode'],
                "StageName": item['StageName']
              }).toList()
            ];
          });
        }

      }
    } catch (error) {
      print('Error: $error');
    }
  }
  Future<void> fetchReason() async {
    try {
      final response = await BusinessPartnerAllService.closeReason();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          reasons = data.map<Map<String, dynamic>>((item) => {
            "Remark": item['Remark'],
            "Dscr": item['Dscr'], // Keeping additional details if needed
            "status": item['status']
          }).toList();
        });
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  String _responseMessage = "";
  bool buttondisable = false;
  Future<void> handleAddStages(opportunityId) async {
    setState(() {
      buttondisable = true;
    });
    try {
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      final data = {
        "SalesOpportunitiesLines": [
          {
            "StartDate":formattedStartDate,
            "StageKey":selectStage,
            "MaxLocalTotal": 80000.0,
            "Remarks":""
          }
        ]
      };
      print('-----------datas---${data}');
      final response = await BusinessPartnerService.addstages (opportunityId, data);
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
  void showStagesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Sales Opportunity Update Successfully !',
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
                    builder: (context) =>  DashboardLeadBPInformationStages(OutstandingId: cardCode, customername: cardName, contactPerson:widget.contactPerson, product: widget.product, application: widget.application, source1: widget.source1, source2: widget.source2, salesOpportunitystartdate: widget.salesOpportunitystartdate, salesOpportunityremark: widget.salesOpportunityremark,startDate:widget.startDate,contactPersonName:widget.contactPersonName,salespersonName:widget.salespersonName,endDate: widget.endDate,salesOpportunity:widget.salesOpportunity,industry:widget.industry,remarks:widget.remarks,opportunityId:widget.opportunityId,PredDate:widget.PredDate),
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
  void CloseReason(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    if (mounted) {
      setState(() {
        selectedReason = null;
      });
    }
  }
  void CloseStages(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    if (mounted) {
      setState(() {
        selectStage = null;
        startdate = DateTime.now();
      });
    }
  }
  void handleStagesSubmit() {
    handleAddStages(opportunityId);
  }
  Future<void> handleAddReason(opprtId) async {
    setState(() {
      buttondisable = true;
    });
    try {

      final data = {
        "U_RFC":selectedReason,
      };

      print("Stages Data: $data");

      final response = await BusinessPartnerService.addCloseReason( opprtId, data);

      if (response.statusCode == 204 ) {
        if (kDebugMode) {
          print("Sales Opportunity Updated Successfully!");
        }
        showCustomDialog1();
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

  // Atert Message
  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Sales Opportunity Stages have been added successfully!',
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
                    builder: (context) =>  DashboardLeadBPTab(OutstandingId: widget.OutstandingId, customername: widget.customername),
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
  void showCustomDialog1() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Sales Opportunity Reason have been added successfully!',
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
                    builder: (context) =>  DashboardLeadBPTab(OutstandingId: widget.OutstandingId, customername: widget.customername),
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
  void handleStagesReason() {
    handleAddReason(opportunityId);
  }
  void _showAssignModal(BuildContext context) {
    String? selectedReason;
    String? errorMessage; // Error message for dropdown validation

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) { // Allows state changes inside dialog
            return Dialog(
              insetPadding: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(Icons.close, color: Colors.grey),
                        ),
                      ),
                      Text(
                        'Close Sales Opportunity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffB40028),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Text('Reason', style: TextStyle(color: Colors.black, fontSize: 16)),
                          const SizedBox(width: 4),
                          Text('*', style: TextStyle(color: Colors.red, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedReason,
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedReason = newValue;
                            errorMessage = null; // Clear error when selected
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey), // Default border color
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey),                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                        isExpanded: true,
                        items: reasons.map((item) {
                          return DropdownMenuItem<String>(
                            value: item['Remark'],
                            child: Text(item['Remark'] ?? '', overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        hint: Text('Select Reason'),
                      ),


                      if (errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, left: 5),
                          child: Text(
                            errorMessage!,
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (selectedReason == null) {
                              setState(() {
                                errorMessage = "Please Select Reason"; // Show error
                              });
                            } else {
                              buttondisable ? null : handleAddReason( opportunityId);
                              Navigator.pop(context); // Close dialog after saving
                            }
                          },
                          child: Text('Save', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAssignModalWithDate(BuildContext context) {
    String? errorStage;
    String? errorDate;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(Icons.close, color: Colors.grey),
                        ),
                      ),
                      Text(
                        'Add Stage',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffB40028),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Stage Label
                      Row(
                        children: [
                          Text('Stage', style: TextStyle(color: Colors.black, fontSize: 16)),
                          const SizedBox(width: 4),
                          Text('*', style: TextStyle(color: Colors.red, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Stage Dropdown
                      DropdownButtonFormField<int>(
                        value: selectStage,
                        onChanged: (int? newValue) {
                          setState(() {
                            selectStage = newValue;
                            errorStage = null; // Clear error
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey), // Default border color
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey),                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                        items: stages.map((Map<String, dynamic> item) {
                          return DropdownMenuItem<int>(
                            value: item['StageCode'],
                            child: Text(item['StageName'] ?? ''),
                          );
                        }).toList(),
                        hint: Text('Select Stages'),
                      ),

                      // Error Message for Stage
                      if (errorStage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, left: 5),
                          child: Text(
                            errorStage!,
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // Date Label
                      Row(
                        children: [
                          Text('Date', style: TextStyle(color: Colors.black, fontSize: 16)),
                          const SizedBox(width: 4),
                          Text('*', style: TextStyle(color: Colors.red, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Date Picker Field
            GestureDetector(
            onTap: _showstartdatePicker, // Single trigger for picker
            child: Container(
            decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.withOpacity(0.5)),
            ),
            child: TextField(
            controller: startdateController,
            readOnly: true, // Prevent manual input
            onTap: _showstartdatePicker, // Optional, keeps same behavior
            decoration: InputDecoration(
            contentPadding: EdgeInsets.only(left: 10, right: 10, top: 10),
            border: InputBorder.none,
            suffixIcon: IconButton(
            icon: Icon(Icons.calendar_month_outlined,
            size: 20, color: Color(0xffB40028)),
            onPressed: _showstartdatePicker,
            ),
            ),
            ),
            ),
            ),

                      // Error Message for Date
                      if (errorDate != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, left: 5),
                          child: Text(
                            errorDate!,
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              // Validation for Stage
                              if (selectStage == null) {
                                errorStage = "Stage is required";
                              }

                              // Validation for Date
                              if (startdateController.text.isEmpty) {
                                errorDate = "Date is required";
                              }
                            });

                            // Proceed only if no errors
                            if (selectStage != null && startdateController.text.isNotEmpty) {
                              buttondisable ? null : handleAddStages( opportunityId);
                              Navigator.pop(context);
                            }
                          },
                          child: Text('Save', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override

  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          // Navigator.pop(context);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DashboardLead(
                // OutstandingId: cardCode,
                // customername: cardName,
              ),
            ),
          );
          return false;// Prevent the default back button action (i.e., pop the current screen)
        },
    child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xffB40028),
            title: const Text(
              'Sales Opportunity',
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
                    builder: (context) => DashboardLead(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );
                // Navigator.of(context).push(
                //   MaterialPageRoute(
                //     builder: (context) => DashboardLead(
                //       // OutstandingId: cardCode,
                //       // customername: cardName,
                //     ),
                //   ),
                // );
                // Navigator.of(context).pop(); // Close current screen
                //
                // Navigator.pushAndRemoveUntil(
                //   context,
                //   MaterialPageRoute(builder: (context) => DashboardLeadBPTab(OutstandingId:widget.OutstandingId,customername: widget.customername,)),
                //       (Route<dynamic> route) => false,
                // ); // Navigate to Product screen and remove previous routes
                // Navigator.pop(context);
              },
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(50.0), // Adjust the height as needed
              child: Container(
                color: Colors.white, // Set background color to white
                child: const TabBar(
                  indicator: UnderlineTabIndicator(
                    borderSide: BorderSide(color: Color(0xffB40028),  width: 2.0),
                  ),
                  labelColor: Colors.black,
                  tabs: [
                    Tab(
                      child: Text(
                        'Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'Stages',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.normal,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          backgroundColor: const Color(0xffF0F1F5),
          body: TabBarView(
            children: [
              DashboardLeadBPInformationTab(OutstandingId: widget.OutstandingId,customername:widget.customername,salesOpportunityremark:widget.salesOpportunityremark,product:widget.product,application:widget.application,startDate:widget.startDate,contactPersonName:widget.contactPersonName,salespersonName:widget.salespersonName,endDate:widget.endDate,salesOpportunity:widget.salesOpportunity,industry:widget.industry,remarks:widget.remarks,opportunityId:widget.opportunityId,PredDate:widget.PredDate),
              DashboardLeadBPStagesTab(OutstandingId: widget.OutstandingId,customername:widget.customername,contactPerson:widget.contactPerson,product:widget.product,application:widget.application,source1:widget.source1,source2:widget.source2,salesOpportunitystartdate:widget.salesOpportunitystartdate,salesOpportunityremark:widget.salesOpportunityremark,opportunityId:widget.opportunityId,),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Lost Button (taking up half width)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _showAssignModal(context); // Open Lost modal
                    },
                    child: Text('Lost'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Color(0xffB40028),
                      textStyle: TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8), // Add spacing between buttons
                // Stages Button (taking up half width)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _showAssignModalWithDate(context); // Open Stages modal
                    },
                    child: Text('Stages'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Color(0xffB40028),
                      side: BorderSide(color: Color(0xFFB40028), width: 2),
                      textStyle: TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    // )
    );
  }
}

