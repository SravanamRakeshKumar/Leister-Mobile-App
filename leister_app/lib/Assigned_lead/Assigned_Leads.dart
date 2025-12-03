import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Assigned_lead/AssignLeadBP/AssignLeadBPTab.dart';
import 'package:leister_app/Assigned_lead/Lead_Verfication.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:leister_app/DBServices/AssignLeadService.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:flutter/gestures.dart';

class AssignedLead extends StatefulWidget {
  @override
  _AssignedLeadState createState() => _AssignedLeadState();
}

class _AssignedLeadState extends State<AssignedLead> {
  String responseMessage = '';
  String? cardCode;
  String? role;
  DateTime? startDate;
  DateTime? endDate;
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedCardCode = prefs.getString('cardcode');

    setState(() {
      fetchleadStatus();
      cardCode = storedCardCode;
    });
  }
  String? selected = 'Unattended';
  String? salesPersonCode;
  String? region;
  String  bline="";
  String fromdate="";
  String todate="";
  String status="";

  String? userId;
  @override
  void initState() {
    super.initState();
    _initializeCurrentMonthDates();
    loadUserData();
    getSessionId();

  }
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    role = prefs.getString('role') ?? '';
    print('*******role*****role----${role}');
    if (role == "Admin" || role == "Lead Management") {
      print('----------------------------------------Running fetchAdminData()');
      fetchAdminData();
    } else {
      print('%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%Running fetchALLData() for CardCode: $role');
      fetchAssigned(cardCode!);
    }

  }
  String leadstatus="";
  Future<void> fetchAdminData() async {
    setState(() {
      isLoading = true;
      AssignedData = [];
      filteredAssignedData = [];
    });
    String formattedStartDate = DateFormat('yyyy-MM-dd').format(startDate ?? DateTime.now());
    String formattedEndDate = DateFormat('yyyy-MM-dd').format(endDate ?? DateTime.now());
    try {
      final response = await AssignLeadService.selectAdminAssignedLeads(selectstatus!,leadstatus,formattedStartDate,formattedEndDate);
      print('response-------------------------- ${response}');

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        print('responseBody-------------------------- $responseBody');

        if (responseBody != null && responseBody.isNotEmpty) {

          setState(() {
            AssignedData.addAll(List<Map<String, dynamic>>.from(responseBody));
            AssignedData.sort((a, b) {
              int startA = a['AssignedDate'] ?? 0;
              int startB = b['AssignedDate'] ?? 0;
              return startB.compareTo(startA); // Descending
            });
            filteredAssignedData = List.from(AssignedData);
            isLoading = false;
          });
        } else {
          print('No assigned leads found.');
          setState(() => isLoading = false);
        }
      } else {
        print('Failed to load assigned leads. Status code: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching assigned leads: $e');
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
    }
  }


  String? selectstatus="Unattended";
  List<Map<String, dynamic>>statusItems = [];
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
            statusItems = fetchedStatus;
            selectstatus = "Unattended"; // Default selected value
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  bool hasData = false;

  void handlePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }  bool isLoading = true;
  List<Map<String, dynamic>> AssignedData = [];
  List<Map<String, dynamic>> filteredAssignedData =[];
  Future<void> fetchAssigned(String? cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      String formattedStartDate = DateFormat('yyyy-MM-dd').format(startDate ?? DateTime.now());
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(endDate ?? DateTime.now());
      setState(() {
        isLoading = true;
        AssignedData = [];
        filteredAssignedData = [];
      });
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          List<Future> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode'].toString();
            final data = {
              "costCenter": userReportingcode,
              "startDate": formattedStartDate,
              "endDate": formattedEndDate,
              "slpCode": usercode,
              "status" : selectstatus,
              "leadStatus":status
            };
            print('----data-----${data}');

            final response = await AssignLeadService.selectAssignLeadReport(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              if (responseBody != null && responseBody.isNotEmpty) {
                setState(() {
                  AssignedData.addAll(responseBody.cast<Map<String, dynamic>>());
                  AssignedData.sort((a, b) {
                    int startA = a['AssignedDate'] ?? 0;
                    int startB = b['AssignedDate'] ?? 0;
                    return startB.compareTo(startA); // Descending
                  });
                  filteredAssignedData = List.from(AssignedData);
                });
                // print('----Assign-----${filteredAssignedData}');

              }
            } else {
              print("API Error: ${response.statusCode} - ${response.body}");
            }
          }).toList();

          await Future.wait(apiCalls);
        }
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }
  void _initializeCurrentMonthDates() {
    DateTime now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1); // First day of the month
    endDate = DateTime(now.year, now.month + 1, 0); // Last day of the month
  }
  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }
  Future<void> _selectDateRange(BuildContext context) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
        // Print the updated date range
        print('Selected Range: ${formatDate(startDate)} to ${formatDate(endDate)}');
      });

      // Fetch the data with the updated date range
      loadUserData();
      ();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent the default back button action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xffB40028),
          title: const Text(
            'Assigned Leads',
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
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
        backgroundColor: const Color(0xffF0F1F5),
        body:    Column(
          children: [
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
              child:GestureDetector(
                onTap: () => _selectDateRange(context),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4, spreadRadius: 1),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${formatDate(startDate)} to ${formatDate(endDate)}',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.calendar_month_outlined, color: Color(0xFFB40028)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),
            // SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child:
                DropdownButtonFormField<String>(
                  value: selectstatus,
                  onChanged: (String? newValue) {
                    setState(() {
                      selectstatus = newValue;
                    });
                    loadUserData();

                  },
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: Align(
                    alignment: Alignment.bottomCenter,
                    child: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                  ),
                  isExpanded: true,
                  items: statusItems.map((item) {
                    return DropdownMenuItem<String>(
                      value: item['StatusCode'],
                      child: Container(
                        width: double.infinity,
                        child: Text(item['StatusName'] ?? '', overflow: TextOverflow.ellipsis),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            SizedBox(height: 15,),
            filteredAssignedData.isEmpty && !isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
                child: Text(
                  'No Data',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            )
                : isLoading
                ? Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xffB40028),
                ),
              ),
            )
                : Expanded(
              child: ListView.builder(
                itemCount: filteredAssignedData.length,
                itemBuilder: (context, index) {
                  print("filteredAssignedData****** $filteredAssignedData");
                  var item = filteredAssignedData[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
                  var assigneddateRaw = item['AssignedDate'];
                  String assigneddate = 'null';
                  if (assigneddateRaw != null) {
                    try {
                      int timestamp = int.parse(assigneddateRaw.toString());
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      assigneddate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var requirement = (item['Requirement']?.isNotEmpty ?? false)
                      ? item['Requirement']
                      : "null";
                  var reasonforstatus = (item['ReasonofStatus']?.isNotEmpty ?? false)
                      ? item['ReasonofStatus']
                      : "";
                  var source = (item['Source']?.toString().isNotEmpty ?? false)
                      ? item['Source'].toString()
                      : "null";
                  var contactName = (item['ContactName']?.isNotEmpty ?? false)
                      ? item['ContactName']
                      : "null";
                  var bpname = (item['BPName']?.isNotEmpty ?? false)
                      ? item['BPName']
                      : "null";
                  print("assigneddate Raw: $bpname");

                  var bpcode = (item['BPCode']?.isNotEmpty ?? false)
                      ? item['BPCode']
                      : "null";
                  var state = (item['State']?.isNotEmpty ?? false)
                      ? item['State']
                      : "null";
                  var region = (item['Region']?.isNotEmpty ?? false)
                      ? item['Region']
                      : "null";
                  var status = (item['Status']?.isNotEmpty ?? false)
                      ? item['Status']
                      : "null";
                  var leadId = item['LeadID']?.toString() ?? "null";
                  var bline = item['BusinessLine']?.toString() ?? "null";  // <- Correct handling
// <- Correct handling
                  var Cellular = item['Cellular']?.toString() ?? "null";
                  var City = item['City']?.toString() ?? "null";
                  var salesPerson = item['FSEName']?.toString() ?? "null";
                  var AccDate = item['AcceptedFromDate']?.toString() ?? '';
                  if (AccDate != 'null') {
                    try {
                      int timestamp = int.tryParse(AccDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      AccDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var remark = (item['AcceptedRemarks']?.toString() ?? '');
                  return  Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LeadVerfication(contactname:contactName,bpname:bpname,bpcode:bpcode,state:state,region:region,leadId:leadId, City: City,status:status,reasonforstatus:reasonforstatus,AccDate:AccDate,remark:remark)), // Navigate to next screen
                          );
                        },
                        child: Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.fromLTRB(23.0, 0, 0, 0),
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: bpname, // Normal name
                                          style: const TextStyle(
                                            color: Color(0xffB40028),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: " (",
                                          style: TextStyle(
                                            color: Color(0xffB40028),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text: bpcode, // Only this part is clickable + underline
                                          style: const TextStyle(
                                            color: Color(0xffB40028),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            decoration: TextDecoration.underline,
                                            decorationColor: Color(0xffB40028),
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => AssignLeadBPTab(
                                                    OutstandingId: bpcode,
                                                    customername: bpname,
                                                  ),
                                                ),
                                              );
                                            },
                                        ),
                                        const TextSpan(
                                          text: ")",
                                          style: TextStyle(
                                            color: Color(0xffB40028),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.fromLTRB(0.0, 0, 0, 0),
                                child: IconButton(
                                  icon: const Icon(Icons.add_ic_call, size: 20.0),
                                  color: const Color(0xff17AF1C),
                                  onPressed: () {
                                    handlePhoneCall(Cellular); // Call the function with the number
                                  },
                                ),
                              ),
                            ],
                          ),

                            Column(
                                children: [
                                  Divider(color: Color(0xffE7E9EE), thickness: 2,height: 0, ),
                                ],
                              ),
                              SizedBox(height: 10,),
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, right: 16.0),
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
                                                leadId,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,

                                                ),
                                              ),
                                              Text(
                                                "Lead Id",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,

                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                // Cellular,
                                                "${Cellular}",
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                "Cellular",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                requirement,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                "Requirement",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,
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
                                                assigneddate,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                "Assigned Date",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                source,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                "Source 1",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                salesPerson,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                "Sales Person",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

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
                      )

                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
