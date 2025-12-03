import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Assigned_lead/Assigned_Leads.dart';
import 'package:leister_app/DBServices/LeadEnquiryService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BPLeadEnquiryService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/LeadNumberService.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ReassignLeadEnquiryService.dart';
import 'package:leister_app/DBServices/UserMappingService.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLead.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/UnAssignedservice.dart';
import '../DBServices/ServiceLayerService/FCMTokenService.dart';
import 'package:flutter/foundation.dart';
import 'package:leister_app/DBServices/RoleService.dart';

class DashboardLeadEnquiry extends StatefulWidget {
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
  final String EndDate;
  final String StartDate;
  final String groupCode;
  final String productList;
  const DashboardLeadEnquiry({Key? key,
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
    required this.StartDate,
    required this.EndDate,
    required this.groupCode,
    required this.productList,

  })
      : super(key: key);
  @override
  _DashboardLeadEnquiryState createState() => _DashboardLeadEnquiryState();
}

class _DashboardLeadEnquiryState extends State<DashboardLeadEnquiry> {

  String fscCode = '';
  String id = '';
  String code = '';
  String cityError = '';
  String bpName='';
  String responseMessage = "";
  String description = "";
  String newsource2 = "";
  TextEditingController newsource2Controller = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  String eMessageid = "";
  String requirements = "";
  TextEditingController eMessageidController = TextEditingController();
  TextEditingController requirementsController = TextEditingController();
  String descriptionError = "";
  String selectSource2='';
  String eMessageCompaign = "";
  TextEditingController eMessageCompaignController = TextEditingController();
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    fetchApplication();

    fetchSource1();
    if (selectSource1 != null && selectSource1!.isNotEmpty) {
      fetchSource2(selectSource1!);
    }    // fetchSource2(selectSource1!);

    fetchproduct(selectapplication!);

    fetchupdateLeadNumber(code);
    fetchupdateLeadNumber(code);
    fetchleadQualification();


  }

  String leadId="";
  List<String>? leadcode;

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
  String? selectedCostCenter;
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
  }
  int? selectFSCCode;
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
  String productError = '';
  String startdateError = '';
  String enddateError="";
  DateTime startdate = DateTime.now();
  String startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController startdateController = TextEditingController();
  DateTime enddate = DateTime.now();
  String enddateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController enddateController = TextEditingController();
  DateTime statusdate = DateTime.now();
  String statusdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
  final TextEditingController statusdateController = TextEditingController();
  final TextEditingController leadStatuController = TextEditingController(text: "Open");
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
          startdateError = '';
        }
      })
    });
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
          enddateError = '';
        }
      })
    });
  }

  void _showstatusSincedatePicker() {
    showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2050))
        .then((value) => {
      setState(() {
        if (value != null) {
          statusdate = value;
          statusdateFormat =
              DateFormat('dd-MM-yyyy').format(statusdate);
          statusdateController.text = statusdateFormat;
        }
      })
    });
  }
  void initState() {
    super.initState();
    fetchRegion();
    bpName=widget.cardName;
    selectQualification=widget.qualification;
    businessline = widget.bline ?? "";
    selectedSalesCode = int.tryParse(widget.salesPerson ?? '');
    selectedRegionOption = int.tryParse(widget.groupCode ?? '');
    selectSource1=widget.source1;

    selectapplication=widget.segment;
    if(selectapplication!=null) {
      selectProduct = widget.productList;
    }
    // if(selectSource1!=null) {
      selectSource2=widget.source2;
    // }
    leadId=widget.id;
    print('============businessline=======${widget.bline}${widget.salesPerson}${widget.groupCode}${widget.source2}');
    id=widget.id;
    code=widget.code;
    requirements = widget.requirements?.trim().isNotEmpty == true
        ? widget.requirements!
        : '';
    requirementsController.text = requirements;
    descriptionController.text = requirements;
    startdateController.text=widget.StartDate;
    enddateController.text=widget.EndDate;

    fetchBpCode();
    getSessionId();
    loadUserData();

    statusdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    statusdateController.text = statusdateFormat;

    print('--------leadcode${leadcode}${widget.StartDate}${widget.EndDate}');
    descriptionController.addListener(() {
      setState(() {
        requirementsController.text = descriptionController.text;
      });
    });
  }
  //String? ;
  String? salesPersonCode;
  String? regionCode;
  String? bline;
  String? region;
  String? cardCode;
  int ? selectedRegionOption;
  String ?selectRegionName;
  List<Map<String, dynamic>>regionOptions = [];
  List<Map<String, dynamic>>filterregionOptions = [];
  List<Map<String, dynamic>> allSalesPersons = [];      // Full list from API (with bline + region)
  List<Map<String, dynamic>> filteredSalesPersons = [];
  String? role;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    region = prefs.getString('region') ?? '';
    name = prefs.getString('name') ?? 'name';
    role = prefs.getString('role') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchSalesPersons().then((_) {
      fetchBusinessLine(cardCode); // only after salesPersons ready
    });

    fetchData(businessline!);
    print('--------------${selectedSalesCode}');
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
  }
  // Future<void> fetchData(bline) async {
  //   try {
  //     final response = await UserMappingService.selectBlineAddlead(bline);
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       print("============ Bline Data ============ $data");
  //
  //       // Example: ["LI-0002", "LI-0236", "LI-0221", ...]
  //       List<String> allowedCostCenters = List<String>.from(data);
  //
  //       // 🔥 Filter salesPersons based on CostCenter
  //       final filtered = salesPersons
  //           .where((sp) => allowedCostCenters.contains(sp['costCenter']))
  //           .toList();
  //
  //       print("✅ Filtered SalesPersons: $filtered");
  //
  //       setState(() {
  //         filteredSalesPersons = filtered;
  //       });
  //     }
  //   } catch (error) {
  //     print('Error: $error');
  //   }
  // }



  void showUpdate() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Lead Enquiry & Opportunity updated successfully!',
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
                      builder: (context) => AssignedLead()),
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
      // Reset errors first
      businesslineError = '';
      salespersonError = '';
      segmentError = '';
      selectQualificationError = '';
      applicationError = '';
      requirementsError = '';
      productError = '';
      regionError = '';
      startdateError = '';
      enddateError = '';

      if (businessline == null || businessline!.isEmpty) {
        businesslineError = 'Please Select Business Line';
      }
      if (selectedSalesCode == null) {
        salespersonError = 'Please Select Sales Person';
      }
      if (selectQualification == null) {
        selectQualificationError = 'Please Select Qualification';
      }
      if (selectapplication == null) {
        applicationError = 'Please Select Segment';
      }
      if (requirementsController.text.isEmpty) {
        requirementsError = 'Please Enter Requirements';
      }
      if (selectProduct == null) {
        productError = 'Please Select Product';
      }
      if (selectedRegionOption == null) {
        regionError = 'Please Select Region';
      }
      if (startdateController.text.isEmpty) {
        startdateError = 'Please Select Start Date';
      }
      if (enddateController.text.isEmpty) {
        enddateError = 'Please Select End Date';
      }
    });

    // ✅ Proceed only if no errors
    if (businesslineError.isEmpty &&
        salespersonError.isEmpty &&
        applicationError.isEmpty &&
        selectQualificationError.isEmpty &&
        requirementsError.isEmpty &&
        productError.isEmpty &&
        regionError.isEmpty &&
        startdateError.isEmpty &&
        enddateError.isEmpty) {
      print('✅ Validation passed');
      print('Selected Sales Person Code: $selectedSalesCode');

      // 👉 Now submit
      handleSubmit();
    }
  }

  // void handleValitation() {
  //   setState(() {
  //     if (businessline== null) {
  //       businesslineError = 'Please Select Business Line';
  //     }
  //     if (selectedSalesCode== null) {
  //       salespersonError = 'Please Select Sales Person';
  //     }
  //     if (selectSegment == null) {
  //       segmentError = 'Please Select Segment';
  //     }
  //     if (selectQualification == null) {
  //       selectQualificationError = 'Please Select Qualification';
  //     }
  //     // if (requirementsController.text.isEmpty) {
  //     //   requirementsError ='Please Enter Requirements';
  //     // }
  //     // if (eMessageidController.text.isEmpty) {
  //     //   eMessageidError ='Please Enter E_Message Id';
  //     // }
  //     // if (eMessageCompaignController.text.isEmpty) {
  //     //   eMessageCompaignError ='Please Enter E-MessgeCampaign';
  //     // }
  //     // if (descriptionController.text.isEmpty) {
  //     //   descriptionError ='Please Enter Description';
  //     // }
  //
  //   });
  //
  //   if (
  //   businesslineError!= null&&
  //       salespersonError!= null&&
  //       segmentError !=null &&
  //       selectQualificationError!= null
  //   //     &&
  //   //     requirementsError.isEmpty&&
  //   //     eMessageCompaignError.isEmpty&&
  //   // eMessageidError.isEmpty&&
  //   //     descriptionError.isEmpty
  //   // )
  //   )
  //   {
  //     // print('leadcode!.first=======${leadcode!.first}=======');
  //
  //     handleSubmit;
  //   }
  // }
  void handleSubmit() {
    print('leadcode!.first=======${leadcode!.first}=======');
    // if (leadcode != null && leadcode!.isNotEmpty) {
    //   handleUpdate( leadcode!.first);

    // }
    handleReassignUpdate(code);

  }


  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success!'),
          content: Text('Enquiry Lead Created Successfully!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (context) => DashboardLead()),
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
  Future<void> handleUpdate(cardcode) async {
    setState(() {
      buttondisable = true;
    });
    String salesPersonName = selectedSalesPerson?['name'] ?? "";
    try {
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedEndDateDate = DateFormat("dd-MM-yyyy").parse(enddateController.text);
      String formattedEndDate = DateFormat("yyyy-MM-dd").format(parsedEndDateDate);
      DateTime parsedStatusDate = DateFormat("dd-MM-yyyy").parse(statusdateController.text);
      String formattedStatusDate = DateFormat("yyyy-MM-dd").format(parsedStatusDate);
      final   data = {
        //   "Code": code,
        // "U_CardCode": bpCode,
        "AIS_LED1Collection": [{
          "LineId":widget.lineId,
          "U_LeadId": leadId,
          "U_BusnLine": businessline,
          "U_Requimnt": requirementsController.text,
          "U_Desction": selectProduct,
          "U_Segment": selectapplication,
          "U_StrtDate": formattedStartDate,
          "U_EndDate": formattedEndDate,
          "U_EmssgeId": eMessageid,
          "U_LeadSts": "O",
        }],
        "AIS_LED2Collection": [{
          "LineId":widget.lineId,
          "U_LeadId": leadId,
          "U_Quation": selectQualification,
          "U_Status": "Unattended",
          "U_Reason": "",
          "U_Stausice": formattedStatusDate,

        }],
        "AIS_LED3Collection": [{
          "LineId":widget.lineId,
          "U_LeadId": leadId,
          "U_Source": selectSource1,
          "U_Source2":selectSource2,
          "U_EmsgeCam": eMessageCompaign,
        }],
        "AIS_LED4Collection": [{
          "LineId":widget.lineId,
          "U_LeadId": leadId,
          "U_FscName": salesPersonName,
          "U_FscCode": selectedSalesCode,
          "U_Asgnby":name,
        }],
        "AIS_LED5Collection": [{
          "LineId":widget.lineId,
          "U_LeadId": leadId,
          "U_CoorName": name,


        }]
      };

      print('-------data1-----${data}');
      final response = await BpLeadEnquiryService.updatBPenquirty( cardcode, data);
      if (response.statusCode == 204) {
        print("Lead enquiry reassigned successfully!");
        // await handleReassignUpdate(cardcode);
        handleLeadEnquiryNotification(leadId);

      }
      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to update Reassign Lead Enquiry";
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
  Future<void> handleReassignUpdate(code) async {
    setState(() {
      buttondisable = true;
    });
    try {

      final data = {
        // "SalesOpportunitiesLines": [
        //   {
        "CardCode":code,
        "GroupCode":selectedRegionOption,
        "U_BLine": businessline,
        "SalesPersonCode":selectedSalesCode
        //   }
        // ]
      };
      print('-----------datas---${data}');
      final response = await ReassignleadEnquiryService.updateReassignLeadEnquiry (code, data);
      if (response.statusCode == 204 ) {
        // if (kDebugMode) {
        //   print("Sales Opportunity Updated Successfully!");
        // }
        await handleUpdate( leadcode!.first);
      } else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to update Reassign Lead Enquiry.";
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
  Future<void> handleLeadEnquiryNotification(leadId) async {
    try {

      String salesPersonName = selectedSalesPerson?['name'] ?? "";
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedEndDate = DateFormat("dd-MM-yyyy").parse(enddateController.text);
      String formattedEndDate = DateFormat("yyyy-MM-dd").format(parsedEndDate);
      final   data = {
        "costCenter": selectedCostCenter,
        "businessLine":businessline,
        "bpCode": code ,
        "bpName": bpName,
        "leadNumber": code,
        "startDate":formattedStartDate,
        "endDate": formattedEndDate,
        "leadId": leadId,
        "source1": selectSource1,
        "source2":selectSource2,
        "salesPersonName": salesPersonName,
        "salesPersonCode": selectedSalesCode ,
        "status": "Unattended",
        "reason":"",
        "segment":selectapplication,
        "product":selectProduct
      };
      print('-------LeadEnquiryNotification-----$data');
      final response = await LeadEnquiryNotificationService.updateLeadEnquiryNotification(leadId,data);
      if (response.statusCode == 200) {
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to send enquiry lead.";
        showCustomDialog();
      }
    } catch (e) {
      _responseMessage = "Error while sending enquiry: ${e.toString()}";
      showCustomDialog();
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
          builder: (context) => DashboardLead()),
    );
  }
  String? selectapplication;
  List<Map<String, dynamic>>applicationItems = [];
  String applicationError= '';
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
  String? selectProduct;
  List<Map<String, dynamic>> productItems = [];
  Future<void> fetchproduct( selectapplication) async {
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
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => DashboardLead()),
        );
        return false; // Prevent the default back button action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Reassign to Lead Enquiry',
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
                    builder: (context) => DashboardLead()),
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
                      controller: TextEditingController(text: code),  // Bind the leadNumber here
                      onChanged: (value) {
                        setState(() {
                          code = value;
                        });
                      },
                      style: TextStyle(color: Colors.grey), // Set text color to gray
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
                      style: TextStyle(color: Colors.grey), // Set text color to gray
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
                  text: 'Lead Number', // Default style applied here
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
                      controller: TextEditingController(text: leadId),  // Bind the leadId here
                      onChanged: (value) {
                        setState(() {
                          leadId = value;
                        });
                      },
                      style: TextStyle(color: Colors.grey), // Set text color to gray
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
                  text: 'Business Line', // Default style applied here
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
                  value: businessline != "" ? businessline : null,
                  onChanged: (String? newValue) {
                    setState(() {
                      businessline = newValue ?? "";
                      businesslineError = '';
                      filteredSalesPersons = [];  // 🔥 clear immediately
                      selectedSalesCode = null;   // 🔥 reset selection
                      selectedSalesPerson = {};
                      filterregionOptions = [];  // 🔥 clear immediately
                      selectedRegionOption = null;
                      // 🔥 reset object
                    });

                    if (businessline!=null) {
                      fetchData(businessline!);
                    }
                  },

                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                  items: businesslineItems.map((option) {
                    return DropdownMenuItem<String>(
                      value: option['value'],
                      child: Text(option['label'] ?? ''),
                    );
                  }).toList(),
                  hint: Text('Select Business Line'),
                )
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
              child: DropdownButtonFormField<int>(
                value: selectedSalesCode,
                onChanged: (int? newValue) {
                  setState(() {
                    selectedSalesCode = newValue;

                    final selected = filteredSalesPersons.firstWhere(
                          (sp) => sp['code'] == newValue,
                      orElse: () => {},
                    );

                    if (selected.isNotEmpty) {
                      selectedSalesPerson = selected;
                      selectedCostCenter = selected['costCenter'];
                      filterregionOptions = [];  // 🔥 clear immediately
                      selectedRegionOption = null;
                    }
                    print('----------selectedCostCenter-------------${selectedCostCenter}');
                    salespersonError = "";
                  });
                  fetchAllRegionData(selectedCostCenter!); // wait until regionOptions is ready
                },

                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),

                items: filteredSalesPersons.map((sp) {
                  return DropdownMenuItem<int>(
                    value: sp['code'],
                    child: Text("${sp['name']}"), // Show name + costCenter
                  );
                }).toList(),
                hint: Text('Select Sales Person'),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  salespersonError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Region',// Default style applied here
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
              DropdownButtonFormField<int>(
                value: (filterregionOptions
                    .where((option) =>
                int.tryParse(option['value'].toString()) == selectedRegionOption)
                    .length == 1)
                    ? selectedRegionOption
                    : null,  // prevent crash

                onChanged: (int? newValue) {
                  setState(() {
                    selectedRegionOption = newValue;
                    regionError = '';

                    final Map<String, dynamic> selectedOption =
                    filterregionOptions.firstWhere(
                          (option) =>
                      int.tryParse(option['value'].toString()) == selectedRegionOption,
                      orElse: () => <String, dynamic>{},
                    );

                    selectRegionName = selectedOption['label']?.toString() ?? '';

                    print("👉 Selected Code: $selectedRegionOption");
                    print("👉 Selected Name: $selectRegionName");
                  });
                },

                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),

                items: filterregionOptions.map((option) {
                  return DropdownMenuItem<int>(
                    value: int.tryParse(option['value'].toString()), // Code
                    child: Text(option['label'] ?? ''), // Name
                  );
                }).toList(),

                hint: Text('Select Region'),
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
                    selectProduct =null;
                    productItems=[];
                  });
                  fetchproduct(selectapplication);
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
                  'Select Segment', // Displayed when selectSegment is null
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
                  text: 'Product List', // Default style applied here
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
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      controller: requirementsController,
                      onChanged: (String newValue) {
                        setState(() {
                          requirementsError = "";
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
                  requirementsError, // Display error message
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
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'End Date', // Default style applied here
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
                      controller: enddateController,
                      readOnly: true,
                      onTap:_showenddatePicker,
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
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  enddateError, // Display error message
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
                  text: 'Qualification', // Default style applied here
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
              width: double.infinity, // Ensure full width
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3),
              ),
              child: DropdownButtonFormField<String>(
                value: selectQualification,
                onChanged: (String? newValue) {
                  setState(() {
                    selectQualification = newValue;
                    selectQualificationError="";
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                icon: Align(
                  alignment: Alignment.bottomCenter, // Align icon to bottom
                  child: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                ),
                isExpanded: true, // Ensures dropdown takes full width
                items: QualificationItem.map((item) {
                  return DropdownMenuItem<String>(
                    value: item['QualificationName'],
                    child: Container(
                      width: double.infinity, // Full width for dropdown items
                      child: Text(item['QualificationName'] ?? '', overflow: TextOverflow.ellipsis),
                    ),
                  );
                }).toList(),
                hint: Text('Select Qualification'),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  selectQualificationError, // Display error message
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
                  text: 'Lead Status', // Default style applied here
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
                      controller: leadStatuController,
                      onChanged: (String newValue) {
                        setState(() {
                          leadstatus = newValue;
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
                      readOnly: true,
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
                  text: 'Status', // Default style applied here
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
                      controller: StatuItemController,
                      onChanged: (String newValue) {
                        setState(() {
                          Itemstatus = newValue;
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
                      readOnly: true,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 15,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Status Since',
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
                      controller: statusdateController,
                      readOnly: true,
                      onTap:_showstatusSincedatePicker,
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
                          onPressed: _showstatusSincedatePicker,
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
                  text: 'Source 1', // Default style applied here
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
            // Container(
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(10.0),
            //     color: Color(0xffE1E2E3), // Gray background color for the container
            //   ),
            //   child:
            //   DropdownButtonFormField<String>(
            //     value: selectSource1,
            //     onChanged: (String? newValue) {
            //       setState(() {
            //         selectSource1 = newValue;
            //         source2Items = [];
            //       });
            //
            //       if (newValue != null) {
            //         fetchSource2( newValue); // Fetch Source 2 after selecting Source 1
            //       }
            //     },
            //     decoration: InputDecoration(
            //       border: InputBorder.none,
            //       contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //     ),
            //     icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
            //     items: source1Items.map((Map<String, dynamic> item) {
            //       return DropdownMenuItem<String>(
            //         value: item['Source1Code'] ?? '',
            //         child: Text(item['Source1Name'] ?? ''),
            //       );
            //     }).toList(),
            //     hint: Text('Select Source 1'),
            //   ),
            //
            //   // DropdownButtonFormField<String>(
            //   //   value: selectSource1, // Keep null initially to show hint
            //   //   onChanged: (String? newValue) {
            //   //     setState(() {
            //   //       selectSource1 = newValue;
            //   //       source2Error='';
            //   //     });
            //   //   },
            //   //   decoration: InputDecoration(
            //   //     border: InputBorder.none,
            //   //     contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //   //   ),
            //   //   icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028),size: 30,),
            //   //   items: source1Items.map((Map<String, dynamic> item) {
            //   //     return DropdownMenuItem<String>(
            //   //       value: item['Source1Code'] ?? '', // Ensure SegmentName is a String
            //   //       child: Text(item['Source1Name'] ?? ''), // Handle null SegmentName
            //   //     );
            //   //   }).toList(),
            //   //   hint: Text(
            //   //     'Select Source 1', // Displayed when selectSegment is null
            //   //   ),
            //   // ),
            //
            // ),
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
                    text: source1Items
                        .firstWhere(
                            (item) => item['Source1Code'] == selectSource1,
                        orElse: () => {})
                        .putIfAbsent('Source1Name', () => ''),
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
            SizedBox(height: 15),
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
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'E-MessgeCampaign', // Default style applied here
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
                      controller: eMessageCompaignController,
                      onChanged: (value) {
                        setState(() {
                          eMessageCompaign=value;
                          eMessageCompaignError="";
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
                  eMessageCompaignError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'E_Message Id',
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
                      controller: eMessageidController,
                      onChanged: (value) {
                        setState(() {
                          eMessageid=value;
                          eMessageidError="";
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
            // Padding(
            //   padding: EdgeInsets.only(left: 10), // Add left margin
            //   child: Align(
            //     alignment: Alignment.topLeft,
            //     child: Text(
            //       eMessageidError, // Display error message
            //       style: TextStyle(
            //         fontSize: 14,
            //         color: Colors.red,
            //         fontFamily: 'Poppins',
            //       ),
            //     ),
            //   ),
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
                  backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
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
