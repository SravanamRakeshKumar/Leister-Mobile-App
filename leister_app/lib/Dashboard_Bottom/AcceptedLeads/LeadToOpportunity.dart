import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Assigned_lead/Assigned_Leads.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/LeadNumberService.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/ServiceLayerService/LeadToOpportunityService.dart';
import 'package:leister_app/DBServices/UserMappingService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLead.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/UnAssignedservice.dart';
import 'package:flutter/foundation.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:intl/intl.dart';

class LeadToOpportunity extends StatefulWidget {
  final String cardName;
  final String id;
  final String code;
  final String requirements;
  final String salesPerson;
  final String segment;
  final String qualification;
  final String bline;
  final String lineId;
  final String source1;
  final String source2;
  final String contactPerson;
  final String groupCode;
  final String category;
  final String requirement;
  final String StartDate;
  final String productList;
  const LeadToOpportunity({Key? key,
    required this.cardName,
    required this.id,
    required this.code,
    required this.requirements,
    required this.salesPerson,
    required this.segment,
    required this.qualification,
    required this.bline,
    required this.lineId,
    required this.source1,
    required this.source2,
    required this.contactPerson,
    required this.groupCode,
    required this.category,
    required this.requirement,
    required this.StartDate,
    required this.productList,
  })
      : super(key: key);
  @override
  _LeadToOpportunityState createState() => _LeadToOpportunityState();
}

class _LeadToOpportunityState extends State<LeadToOpportunity> {

  String fscCode = '';
  String id = '';
  String code = '';
  String selectSource2 = '';
  String cityError = '';
  String bpName='';
  String responseMessage = "";
  String potentialAmount = "";
  String newsource2 = "";
  TextEditingController newsource2Controller = TextEditingController();
  TextEditingController potentialAmountController = TextEditingController();
  TextEditingController predictedClosingDateController = TextEditingController();

  String eMessageid = "";
  String requirements = "";
  String contactPerson = "";

  TextEditingController eMessageidController = TextEditingController();
  TextEditingController contactPersonController = TextEditingController();

  TextEditingController requirementsController = TextEditingController();
  String potentialAmountError = "";
  String predictedClosingDateError = "";

  DateTime date = DateTime.now();

  String dateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController dateController = TextEditingController();
  final TextEditingController SegmentController = TextEditingController();

  String dateError="";
  String startdateError="";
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

  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // fetchSalesName();
    fetchLeadToOppotunityCondition(code,leadId);
    fetchSource1();
    if (selectSource1 != null && selectSource1!.isNotEmpty) {
      fetchSource2(selectSource1!);
    }
    fetchSegment();
    // fetchleadStatus();
    fetchupdateLeadNumber(code);
    fetchleadQualification();
    // fetchRegion();

  }
  int ? selectedRegionOption;
  List<Map<String, dynamic>>regionOptions = [];
  List<Map<String, dynamic>>filterregionOptions = [];
  List<Map<String, dynamic>> filteredSalesPersons = [];
  String? selectedCostCenter;

  Future<void> fetchAllRegionData(usercode) async {
    try {
      final response = await UserMappingService.selectusermaping(usercode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];

        List<Map<String, dynamic>> rOpts = [];
        String normalize(String s) =>
            s.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

        if (rules['GroupName'] != null && regionOptions.isNotEmpty) {
          rOpts = List<String>.from(rules['GroupName'])
              .map<Map<String, dynamic>?>((name) {
            final match = regionOptions.firstWhere(
                  (region) =>
              normalize(region['Name'].toString()) ==
                  normalize(name.toString()),
              orElse: () => {},
            );
            if (match.isNotEmpty) {
              return {
                'label': match['Name'].toString(),
                'value': int.tryParse(match['Code'].toString()) ?? match['Code'],
              };
            }
            return null;
          }).whereType<Map<String, dynamic>>().toList();
        }

        setState(() {
          filterregionOptions = rOpts;

          // Restore region if matches widget
          if ((widget.groupCode ?? '').isNotEmpty) {
            selectedRegionOption = int.tryParse(widget.groupCode!);
          }
        });
      }
    } catch (err) {
      print("❌ Error loading user mapping rules: $err");
    }
  }

  Future<void> fetchRegion() async {
    try {
      final response = await DropdownService.selectregion();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            regionOptions = [
              ...data['value']
                  .map<Map<String, dynamic>>((item) => {
                "Code": item['Code'],
                "Name": item['Name'],
              })
                  .toList()
            ];
            print('-------------Region List----------$regionOptions');
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }  String leadId="";
  List<String>? leadcode;
  String category="";
  String productList="";
  Future<void> fetchupdateLeadNumber(cardCode) async {
    try {
      final response = await UnAssignedService.updateleadNumber( cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody.containsKey('value') && responseBody['value'] is List) {
          setState(() {
            leadcode = (responseBody['value'] as List)
                .map<String>((item) => item['Code'] as String)
                .toList();
            print('********${leadcode}');
          });
        } else {
          print('Response does not contain a valid list under "value"');
        }
      } else {
        print('Failed to retrieve products: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving BP reports: $error');
    }
  }
  String? leadEnquiryCode;
  Future<void> fetchBpCode() async {
    try {
      final response = await LeadNumberService.selectBpCode();
      if (response.statusCode == 200) {
        setState(() {
          leadEnquiryCode = response.body;
        });
      } else {
        print('Failed to retrieve inspection reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving inspection reports: $error');
    }
  }  int? selectFSCCode;
  String? selectFSCName;
  List<Map<String, dynamic>>fscNameCodeMapping = [];

  List<Map<String, dynamic>> salesPersons = [];
  Map<String, dynamic>? selectedSalesPerson;
  int? selectedSalesCode;
  String? selectedSalesName;
  String salespersonError='';
  String usercode = "";
  List<String> selectedBusinessLines = [];
  bool isFirstBusinessLineLoad = true;

  Future<void> fetchSalesPersons() async {
    try {
      final response = await DropdownService.selectSalesperson();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final value = data['value'] ?? [];

        List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(
          value.where((p) => p['SalesPersonCode'] != null).map((p) => {
            "code": p['SalesPersonCode'],  // 🔑 code
            "name": p['Name'],             // 🔑 name
            "costCenter": p['CostCenter'] ?? ""
          }),
        );


        setState(() {
          salesPersons = list;
        });
      }
    } catch (e) {
      print("❌ Error fetching sales persons: $e");
    }
  }  //
  // Future<void> fetchBusinessLine( usercode) async {
  //
  //   try {
  //     final response = await UserMappingService.selectusermaping(usercode);
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       final rules = data['rules'];
  //       List<Map<String, String>> options = [];
  //
  //       if (rules['U_BLine'] != null) {
  //         options = List<String>.from(rules['U_BLine'])
  //             .map((v) => {"label": v, "value": v})
  //             .toList();
  //       }
  //
  //       setState(() {
  //         businesslineItems = options;
  //         businessline = ""; // reset selected
  //       });
  //     }
  //   } catch (err) {
  //     print("❌ Error loading user mapping rules: $err");
  //   }
  // }


  // void handleSalesPersonChange(int? code) {
  //   salespersonError="";
  //
  //   final person = salesPersons.firstWhere(
  //         (p) => p['SalesPersonCode'] == code,
  //     orElse: () => {},
  //   );
  //
  //   if (person.isNotEmpty) {
  //     setState(() {
  //       selectedSalesPerson = person;
  //       selectedSalesCode = person['SalesPersonCode'];
  //       usercode = person['CostCenter'] ?? "";
  //       selectedBusinessLines = [];
  //
  //       print("✅ Selected SalesPerson: ${person['Name']}");
  //       print("   • Code: $selectedSalesCode");
  //       print("   • CostCenter: $usercode");
  //       print("🔄 Cleared Business Lines");
  //       fetchBusinessLine(usercode);
  //     });
  //   } else {
  //     setState(() {
  //       selectedSalesPerson = null;
  //       selectedSalesCode = null;
  //       usercode = "";
  //       selectedBusinessLines = [];
  //
  //       print("ℹ️ SalesPerson cleared; filters reset");
  //     });
  //   }
  // }

  void handleSalesPersonChange(int? code) {
    salespersonError = "";

    final person = salesPersons.firstWhere(
          (p) => p['SalesPersonCode'] == code,
      orElse: () => {},
    );

    if (person.isNotEmpty) {
      setState(() {
        selectedSalesPerson = person;
        selectedSalesCode = person['SalesPersonCode'];
        usercode = person['CostCenter'] ?? '';

        // Reset businessline selection when SalesPerson changes
        businessline = null;
        businesslineItems = [];

        fetchBusinessLine(usercode);
      });
    } else {
      setState(() {
        selectedSalesPerson = null;
        selectedSalesCode = null;
        usercode = "";
        businessline = null;
        businesslineItems = [];
      });
    }
  }


  String ?selectQualification;
  String selectQualificationError="";
  List<Map<String, dynamic>> QualificationItem = [];
  Future<void> fetchleadQualification() async {
    try {
      final response = await DropdownService.selectleadQualification();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            QualificationItem = data['value']
                .where((item) => item['QualificationName'] != null)
                .map<Map<String, dynamic>>((item) => {
              "QualificationName": item['QualificationName'],
              "QualificationCode": item['QualificationCode']
            }).toList();
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }


  String? selectSource1;
  List<Map<String, dynamic>> source1Items = [];
  bool isSource1Selected = false; // Flag to track Source1 selection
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

  List<Map<String, dynamic>> source2Items = [

  ];
  // Future<void> fetchSource2( selectSource1) async {
  //   if (selectSource1 == null || selectSource1.isEmpty) return;  // Prevent API call if null/empty
  //   try {
  //     final response = await DropdownService.selectSource2(selectSource1);
  //     if (response.statusCode == 200) {
  //       var data = jsonDecode(response.body);
  //       if (data.containsKey('value') && data['value'] is List) {
  //         setState(() {
  //           source2Items = [
  //             ...data['value'].map<Map<String, dynamic>>((item) => {
  //               "Source2code": item['Source2code'],
  //               "Source2Name": item['Source2Name']
  //             }).toList()
  //           ];
  //         });
  //       }
  //     }
  //   } catch (error) {
  //     print('Error: $error');
  //   }
  //
  // }
  Future<void> fetchSource2(String selectSource1) async {
    if (selectSource1.isEmpty) return;  // Prevent API call if empty
    try {
      final response = await DropdownService.selectSource2(selectSource1);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          List<Map<String, dynamic>> fetchedItems = [
            ...data['value'].map<Map<String, dynamic>>((item) => {
              "Source2code": item['Source2code'],
              "Source2Name": item['Source2Name']
            }).toList()
          ];

          String? selectedValue;
          if (widget.source2 != null && widget.source2!.isNotEmpty) {
            bool exists = fetchedItems.any((item) => item['Source2Name'] == widget.source2);
            if (exists) {
              selectedValue = widget.source2;
            }
          }

          setState(() {
            source2Items = fetchedItems;
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  String leadCardCode = "";
  String leadLeadId = "";

  Future<void> fetchLeadToOppotunityCondition(String code, String leadId) async {
    try {
      final response = await LeadToOpportunityService.LeadToOppotunityCondition(code, leadId);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data.containsKey('value') && data['value'] is List && data['value'].isNotEmpty) {
          var firstItem = data['value'][0]; // take the first record

          leadCardCode = firstItem['CardCode'] ?? "";
          leadLeadId = firstItem['LeadId'] ?? "";

          print("✅ CardCode: $leadCardCode");
          print("✅ LeadId: $leadLeadId");
        } else {
          print("⚠️ No data found in response.");
        }
      } else {
        print("⚠️ API call failed: ${response.statusCode}");
      }
    } catch (error) {
      print('❌ Error: $error');
    }
  }


  int? selectcontactperson;
  String ?selectLeadStatus;
  List<Map<String, dynamic>> leadStatusMapping = [ {
    "Name":"Open",
    "Code": "O",
  },
    {
      "Name":"Close",
      "Code": "C",
    }
  ];

  String? selectSegment;
  String segmentError='';
  List<Map<String, dynamic>> segmentItems = [

  ];

  Future<void> fetchSegment() async {
    try {
      final response = await DropdownService.selectleadsegment();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            segmentItems = [
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "SegmentCode": item['SegmentCode'],
                "SegmentName": item['SegmentName']
              }).toList()
            ];
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  String? businessline;
  List<Map<String, dynamic>> businesslineItems = [

  ];

  String title = '';
  String contactperson = '';
  String contactnumber = '';
  String servicelandmark = '';
  String city = '';
  String companyname = '';
  String secondarynumber = '';
  String designnation = '';
  String segment = '';
  String email = '';
  String website = '';
  String address2 = '';
  String address1 = '';
  String zipcode = '';
  //Error
  String titleError = '';
  String contactpersonError = '';
  String contactnumberError = '';
  String businesslineError = '';
  String requirementsError = '';
  String regionError = '';
  String eMessageidError = '';
  String eMessageCompaignError = '';
  String stateError = '';
  String name = "";

  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController startdateController = TextEditingController();

  String leadstatus="Open";
  final TextEditingController StatuItemController = TextEditingController(text: "Unattended");
  String Itemstatus="Unattended";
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
          startdateError="";
        }
      })
    });
  }


  void initState() {
    super.initState();
    fetchRegion();

    bpName=widget.cardName;
    selectQualification=widget.qualification;
    businessline=widget.bline;
    SegmentController.text=widget.segment;
    selectedSalesCode = int.tryParse(widget.salesPerson ?? '');
    selectSource1=widget.source1;
    selectSource2=widget.source2;
    contactPerson=widget.contactPerson;
    selectedRegionOption = int.tryParse(widget.groupCode ?? '');
    category=widget.category;
    productList=widget.productList;
    startdateController.text=widget.StartDate;
    leadId=widget.id;
    print('============businessline=======${businessline}${widget.salesPerson}');
    id=widget.id;
    code=widget.code;
    requirements = widget.requirements?.trim().isNotEmpty == true
        ? widget.requirements!
        : '';
    // requirementsController.text = requirements;

    // fetchLeadId();
    fetchBpCode();
    getSessionId();
    loadUserData();
    // fetchReason();
    // startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    // startdateController.text = startdateFormat;


    // print('--------')
  }
  //String? ;
  String? salesPersonCode;
  String? regionCode;
  String? bline;
  String? region;
  String? cardCode;
  String? leads;
  String? role;  void
  loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    region = prefs.getString('region') ?? '';
    name = prefs.getString('name') ?? 'name';
    role = prefs.getString('role') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    // leads = prefs.getString('selectedLead') ?? '';
    fetchSalesPersons().then((_) {
      fetchBusinessLine(cardCode); // only after salesPersons ready
    });

    fetchData(businessline!);
    //
    // print('--------leads------${leads}');
    // print('--------cardCode------${cardCode}');

  }


  Future<void> fetchBusinessLine(usercode) async {
    try {
      final response = await UserMappingService.selectusermaping(usercode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];
        print('********rules**********${rules}');
        // 🔹 Build Business Line Options
        List<Map<String, String>> bopts = [];
        if (rules['U_BLine'] != null) {
          bopts = List<String>.from(rules['U_BLine'])
              .map((v) => {"label": v, "value": v})
              .toList();
        }
        setState(() {
          businesslineItems = bopts;

          if ((widget.bline ?? '').isNotEmpty) {
            businessline = widget.bline!;
            fetchData(businessline!); // filter salespersons for that bline
          }


        });
      }
    } catch (err) {
      print("❌ Error loading user mapping rules: $err");
    }
  }
  Future<void> fetchData(bline) async {
    try {
      final response = await UserMappingService.selectBlineAddlead(bline);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<String> allowedCostCenters = List<String>.from(data);

        final filtered = salesPersons
            .where((sp) => allowedCostCenters.contains(sp['costCenter']))
            .toList();

        setState(() {
          filteredSalesPersons = filtered;

// print('-----filteredSalesPersons----------${filteredSalesPersons}')  ;
          if ((widget.salesPerson ?? '').isNotEmpty) {
            final int? spCode = int.tryParse(widget.salesPerson!);
            if (spCode != null &&
                filtered.any((sp) => sp['code'] == spCode)) {
              selectedSalesCode = spCode;
              selectedSalesPerson =
                  filtered.firstWhere((sp) => sp['code'] == spCode);

              // ⚡ Trigger region fetch based on salesperson's costCenter
              if (selectedSalesPerson != null) {
                selectedCostCenter = selectedSalesPerson!['costCenter'];
              }

              fetchAllRegionData(selectedCostCenter!);
            }
          }
        });
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  void showUpdate() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Lead has been converted to Opportunity successfully!',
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
                    builder: (context) => DashboardLead(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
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


  void handleValitation() {
    setState(() {

      if (dateController.text.isEmpty) {
        dateError ='Please Select Predicted Closing Date';
      }
      if (potentialAmountController.text.isEmpty) {
        potentialAmountError ='Please Enter Potential Amount  ';
      }
      if (startdateController.text.isEmpty) {
        startdateError ='Please Select Start Date';
      }
    });
    if (
    dateError.isEmpty&&
        potentialAmountError.isEmpty&&
    startdateError.isEmpty
    )
    {

      handleAdd();
    }
  }

  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success!'),
          content: Text('Lead To Opportunity  Created Successfully!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DashboardLead(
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
  }
  bool buttondisable = false;
  String _responseMessage="";
  Future<void> handleAdd() async {
    print('*****${date}');
    setState(() {
      buttondisable = true;
    });

    try {
      String getFormattedPotentialAmount(String input) {
        if (input.isEmpty) return '0.0'; // Default fallback
        try {
          return double.parse(input).toStringAsFixed(1);
        } catch (e) {
          return '0.0'; // or show an error message
        }
      }

      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedSCloseDate = DateFormat("dd-MM-yyyy").parse(dateController.text);
      String formattedCloseDate = DateFormat("yyyy-MM-dd").format(parsedSCloseDate);
      String categoryCode = '';
      if (category == 'Cold') {
        categoryCode = 'C';
      } else if (category == 'Warm') {
        categoryCode = 'W';
      } else if (category == 'Hot') {
        categoryCode = 'H';
      }
      final   data = {
        "CardCode":code,
        "SalesPerson": selectedSalesCode,
        "U_Source1": selectSource1,
        "U_Source2": selectSource2,
        // "U_Application":selectSegment ,
        // "U_Product_List": productList,
        "U_Application": SegmentController.text,
        "U_Product_List":productList,
        "U_BLine": businessline,
        "U_LEADID": leadId,
        "StartDate": formattedStartDate,
        "PredictedClosingDate":formattedCloseDate,
        "Industry":22,
        "U_Category": categoryCode,
        "U_IsCnv":name,
        "SalesOpportunitiesLines": [{
          "MaxLocalTotal": getFormattedPotentialAmount(potentialAmount),
        }],

      };
      print('-------data1-----${data}');
      final response = await LeadToOpportunityService.addLeadToOpportunity(data);
      if (response.statusCode == 201) {
        print("LeadToOpportunity created successfully");

        showUpdate();

      }
      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to Lead To Opportunity.";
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
  Future<void> handleNext() async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DashboardLead(
          // OutstandingId: cardCode,
          // customername: cardName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardLead(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Lead To Opportunity',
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
                  builder: (context) => DashboardLead(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );// Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        // backgroundColor: Color(0xffF0F1F5),
        backgroundColor: Colors.white,
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 25,
            horizontal: 20,
          ),
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'BP Code', // Default style applied here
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
                      controller: TextEditingController(text: code),  // Bind the leadNumber here
                      onChanged: (value) {
                        setState(() {
                          code = value;
                        });
                      },
                       // Set text color to gray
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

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
                  text: 'BP Name', // Default style applied here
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
                      controller: TextEditingController(text: bpName),  // Bind the leadNumber here
                      onChanged: (value) {
                        setState(() {
                          bpName = value;
                        });
                      },
                       // Set text color to gray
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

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
                  text: 'Lead ID', // Default style applied here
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
                      controller: TextEditingController(text: leadId),  // Bind the leadId here
                      onChanged: (value) {
                        setState(() {
                          leadId = value;
                        });
                      },
                      // Set text color to gray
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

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
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      controller: TextEditingController(text: contactPerson),  // Bind the leadId here
                      onChanged: (value) {
                        setState(() {
                          contactPerson = value;
                        });
                      },
                       // Set text color to gray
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

                    ),
                  ],
                ),
              ),
            ),

            SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Business Line', // Default style applied here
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
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(
                    text: (businesslineItems.firstWhere(
                          (item) => item['value'] == businessline,
                      orElse: () => <String, String>{"label": ""}, // FIXED
                    ))['label'] ?? "",
                  ),

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.only(left: 10, right: 10),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    fillColor: Color(0xffE1E2E3),
                    filled: true,
                    // hintText: "Select Business Line",
                  ),
                  readOnly: true, // prevent editing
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
                  text: 'Sales Person', // Default style applied here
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
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(
                    // Convert selectedRegionOption (int?) to display name
                    // text: salesPersons.firstWhere(
                    //       (item) => item['SalesPersonCode'] == selectedSalesCode,
                    //   orElse: () => {"Name": ""},
                    // )['Name'],
                    text: filteredSalesPersons
                        .firstWhere(
                          (sp) => sp['code'] == selectedSalesCode,
                      orElse: () => {'name': ''},
                    )['name']
                        .toString(),

                  ),

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.only(left: 10, right: 10),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    fillColor: Color(0xffE1E2E3),
                    filled: true,
                  ),
                  readOnly: true, // prevent editing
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
            ),
          ),
          child: SizedBox(
            height: 53.0, // Adjust height
            child: TextField(
              controller: TextEditingController(
                // Convert selectedRegionOption (int?) to display name
                text: regionOptions.firstWhere(
                      (item) => item['Code'] == selectedRegionOption,
                  orElse: () => {"Name": ""},
                )['Name'],
              ),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 10, right: 10),
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                fillColor: Color(0xffE1E2E3),
                filled: true,
              ),
              readOnly: true, // prevent editing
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
                  text: 'Source 1', // Default style applied here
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
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(
                    // Convert selectedRegionOption (int?) to display name
                    text: source1Items.firstWhere(
                          (item) => item['Source1Code'] == selectSource1,
                      orElse: () => {"Source1Name": ""},
                    )['Source1Name'],
                  ),

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.only(left: 10, right: 10),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    fillColor: Color(0xffE1E2E3),
                    filled: true,
                  ),
                  readOnly: true, // prevent editing
                ),
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Source 2', // Default style applied here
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
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(text: selectSource2),  // Bind the leadNumber here
                  onChanged: (value) {
                    setState(() {
                      selectSource2 = value;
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
                  readOnly: true, // prevent editing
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
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(text: SegmentController.text),  // Bind the leadId here

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.only(left: 10, right: 10),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    fillColor: Color(0xffE1E2E3),
                    filled: true,
                  ),
                  readOnly: true, // prevent editing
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
                  text: 'Product', // Default style applied here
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
                      controller: TextEditingController(text: productList),  // Bind the leadId here
                      onChanged: (value) {
                        setState(() {
                          productList = value;
                        });
                      },
                      // keyboardType: TextInputType.number,
                      // inputFormatters: [
                      //   FilteringTextInputFormatter.digitsOnly, // Allow only digits
                      // ],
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Category', // Default style applied here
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
                      controller: TextEditingController(text: category),  // Bind the leadId here
                      onChanged: (value) {
                        setState(() {
                          category = value;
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
                      readOnly: true,  // Keep it read-only if you don't want the user to modify it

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
                  text: 'Start Date', // Default style applied here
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
                      controller: startdateController,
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
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  startdateError, // Display error message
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
                  text: 'Predicted Closing Date', // Default style applied here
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
                    hintText: "Select Predicted Closing Date", // Placeholder text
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
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Potential Amount', // Default style applied here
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
                      controller: potentialAmountController,
                      onChanged: (String newValue) {
                        setState(() {
                          potentialAmount=newValue;
                          potentialAmountError = "";
                        });
                      },
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // Allow only digits
                      ],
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
                  potentialAmountError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            // SizedBox(
            //   height: 10,
            // ),



            SizedBox(
              height: 20,
            ),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Submit'),
                onPressed:buttondisable ? null :  handleValitation,
                style: ElevatedButton.styleFrom(
                  backgroundColor:  buttondisable ? Colors.grey : Color(0xffB40028),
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
