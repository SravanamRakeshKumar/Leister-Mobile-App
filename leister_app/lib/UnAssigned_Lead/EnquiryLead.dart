import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:leister_app/Assigned_lead/Assigned_Leads.dart';
import 'package:leister_app/DBServices/LeadEnquiryService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BPLeadEnquiryService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:leister_app/DBServices/LeadNumberService.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/UserMappingService.dart';
import 'package:leister_app/UnAssigned_Lead/UnAssigned_Lead.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/UnAssignedservice.dart';
import '../DBServices/ServiceLayerService/FCMTokenService.dart';
import 'package:flutter/foundation.dart';
import 'package:leister_app/DBServices/RoleService.dart';

class EnquiryLead extends StatefulWidget {
  final String cardName;
  final String id;
  final String code;
  final String requirements;
  final String bline;
  final String salesPerson;
  final String regionName;
  const EnquiryLead({Key? key,
    required this.cardName,
    required this.id,
    required this.code,
    required this.requirements,
    required this.bline,
    required this.salesPerson,
    required this.regionName,
  })
      : super(key: key);
  @override
  _EnquiryLeadState createState() => _EnquiryLeadState();
}

class _EnquiryLeadState extends State<EnquiryLead> {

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
  TextEditingController regionNameController = TextEditingController();

  String eMessageCompaign = "";
  TextEditingController eMessageCompaignController = TextEditingController();
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // fetchSalesName();
    fetchSource1();
    fetchApplication();
    fetchSegment();
    // fetchleadStatus();
    fetchupdateLeadNumber(code);
    fetchleadQualification();


  }

  String? leadId;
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


  Future<void> fetchLeadId() async {
    try {
      final response = await LeadNumberService.selectLeadId();
      if (response.statusCode == 200) {
        setState(() {
          leadId = response.body;
        });
        print('----------leadId------${leadId}');
      } else {
        print('Failed to retrieve inspection reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving inspection reports: $error');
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
  }
  int? selectFSCCode;
  String? selectFSCName;
  List<Map<String, dynamic>>fscNameCodeMapping = [];
  List<Map<String, dynamic>> salesPersons = [];
  Map<String, dynamic>? selectedSalesPerson;
  int? selectedSalesCode;
  String salespersonError='';
  String usercode = "";
  List<String> selectedBusinessLines = [];
  Future<void> fetchSalesPersons(role, cardCode) async {
    try {
      List<Map<String, dynamic>> list = [];

      if (role == "Admin" || role == "Lead Management") {
        final response = await DropdownService.selectSalesperson();
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final value = data['value'] ?? [];

          list = List<Map<String, dynamic>>.from(
            value
                .where((p) => p['SalesPersonCode'] != null)
                .map((p) => {
              "SalesPersonCode": p['SalesPersonCode'],
              "Name": p['Name'],
              "CostCenter": p['CostCenter'] ?? ""
            }),
          );
          print('-------------list----------$list');
        }
      } else {
        final response = await RoleService.selectRole(cardCode!);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final reporting = data['userReportingTo'] ?? [];

          list = List<Map<String, dynamic>>.from(
            reporting
                .where((c) => c['usercode'] != null)
                .map((c) => {
              "SalesPersonCode": c['usercode'],
              "Name": c['userReporingname'],
              "CostCenter": c['userReportingcode'] ?? ""
            }),
          );
          print('-------------list----------$list');
        }
      }

      setState(() {
        salesPersons = list;

        // Auto-select SalesPerson based on widget.salesaPerson
        selectedSalesPerson = salesPersons.firstWhere(
              (p) => p['SalesPersonCode'].toString() == widget.salesPerson,
          orElse: () => {},
        );

        if (selectedSalesPerson != null && selectedSalesPerson!.isNotEmpty) {
          selectedSalesCode = selectedSalesPerson!['SalesPersonCode'];
          usercode = selectedSalesPerson!['CostCenter'] ?? '';
          print("Auto-selected SalesPerson: ${selectedSalesPerson!['Name']}");
          print("Auto-fetched CostCenter: $usercode");

          fetchBusinessLine(usercode);
        }
      });
    } catch (e) {
      print("❌ Error fetching sales persons: $e");
    }
  }

  Future<void> fetchBusinessLine(String usercode) async {
    try {
      final response = await UserMappingService.selectusermaping(usercode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];
        List<Map<String, String>> options = [];

        if (rules['U_BLine'] != null) {
          options = List<String>.from(rules['U_BLine'])
              .map((v) => {"label": v, "value": v})
              .toList();
        }

        setState(() {
          businesslineItems = options;

          // Pre-select widget.bline if exists in fetched options
          if (businessline != null && businessline!.isNotEmpty &&
              businesslineItems.any((item) => item['value'] == businessline)) {
            // widget.bline exists in fetched list, keep it
            businessline = businessline;
          } else {
            // else reset
            businessline = null;
          }
        });
      }
    } catch (err) {
      print("❌ Error loading user mapping rules: $err");
    }
  }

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
            source1Items = data['value']
                .map<Map<String, dynamic>>((item) => {
              "Source1Code": item['Source1Code'],
              "Source1Name": item['Source1Name']
            }).toList();
            var defaultItem = source1Items.firstWhere(
                    (item) => item['Source1Name'].contains("IndiaMart"),
                orElse: () => {});

            if (defaultItem.isNotEmpty) {
              selectSource1 = defaultItem['Source1Code'];
              fetchSource2(selectSource1!); // Fetch Source 2 based on default selection
            }
          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  String? selectSource2;
  List<Map<String, dynamic>> source2Items = [];
  Future<void> fetchSource2(String selectedSource1) async {
    if (selectedSource1.isEmpty) return;
    try {
      final response = await DropdownService.selectSource2(selectedSource1);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            source2Items = data['value']
                .map<Map<String, dynamic>>((item) => {
              "Source2code": item['Source2code'],
              "Source2Name": item['Source2Name']
            }).toList();
            var defaultItem = source2Items.firstWhere(
                    (item) => item['Source2Name'] == 'IndiaMart Buy Lead',
                orElse: () => {});

            selectSource2 = defaultItem.isNotEmpty ? defaultItem['Source2Name'] : null;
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
  String productError = '';
  String regionError = '';
  String eMessageidError = '';
  String eMessageCompaignError = '';
  String stateError = '';
  String name = "";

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
    bpName=widget.cardName;
    id=widget.id;
    code=widget.code;
    requirements = widget.requirements?.trim().isNotEmpty == true
        ? widget.requirements!
        : '';
    selectedSalesCode = int.tryParse(widget.salesPerson ?? '');
    print(' int.tryParse*********${widget.salesPerson}');
    businessline=widget.bline;
    requirementsController.text = requirements;
    descriptionController.text = requirements;
    regionNameController.text=widget.regionName;
    fetchLeadId();
    fetchBpCode();
    getSessionId();
    loadUserData();
    // fetchReason();
    startdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    startdateController.text = startdateFormat;
    enddateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    enddateController.text = enddateFormat;
    statusdateFormat = DateFormat('dd-MM-yyyy').format(DateTime.now());
    statusdateController.text = statusdateFormat;
    print('--------leadcode${leadcode}');
    descriptionController.addListener(() {
      setState(() {
        // Update requirementsController whenever description changes
        requirementsController.text = descriptionController.text;
      });
    });
    // print('--------')
  }
  //String? ;
  String? salesPersonCode;
  String? regionCode;
  String? bline;
  String? region;
  String? cardCode;
  String? role;  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    region = prefs.getString('region') ?? '';
    name = prefs.getString('name') ?? 'name';
    role = prefs.getString('role') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchSalesPersons(role!,cardCode!);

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



  void showUpdate() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            'Lead Enquiry updated successfully!',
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
                    builder: (context) => AssignedLead(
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
      businesslineError = '';
      salespersonError = '';
      segmentError = '';
      selectQualificationError = '';

      if (selectapplication == null) {
        applicationError = 'Please Select Segment';
      }
      if (selectQualification == null) {
        selectQualificationError = 'Please Select Qualification';
      }
      if (requirementsController.text.isEmpty) {
        requirementsError = 'Please Enter Requirements';
      }
      if (selectProduct == null ) {
        productError = 'Please Select Product';
      }

    });

    // ✅ Proceed only if no errors
    if (
    applicationError!= null &&
        selectQualificationError.isEmpty
        && requirementsError.isEmpty
        && productError!= null

    ) {
      print('✅ Validation passed');
      print('Selected Sales Person Code: $selectedSalesCode');

      handleSubmit();
    }
  }

  void handleSubmit() {
    if (leadcode != null && leadcode!.isNotEmpty) {
      handleUpdate( leadcode!.first);
    } else {
      handleAdd();
    }
  }
  Future<void> handleAdd() async {

    String salesPersonName = selectedSalesPerson?['Name'] ?? "";

    setState(() {
      buttondisable = true;
    });
    try {
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedEndDate = DateFormat("dd-MM-yyyy").parse(enddateController.text);
      String formattedEndDate = DateFormat("yyyy-MM-dd").format(parsedEndDate);
      DateTime parsedStatusDate = DateFormat("dd-MM-yyyy").parse(statusdateController.text);
      String formattedStatusDate = DateFormat("yyyy-MM-dd").format(parsedStatusDate);

      final data = {
        "Code": leadEnquiryCode,
        "U_CardCode": code,
        "AIS_LED1Collection": [{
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
          "U_LeadId": leadId,
          "U_Quation": selectQualification,
          "U_Status":"Unattended",
          "U_Stausice": formattedStatusDate,
          // "U_Reason": reasonforstatus
        }],
        "AIS_LED3Collection": [{
          "U_LeadId": leadId,
          "U_Source": 1,
          "U_Source2":"IndiaMart Buy Lead",
          "U_EmsgeCam": eMessageCompaign,
        }],
        "AIS_LED4Collection": [{
          "U_LeadId": leadId,
          "U_FscName": salesPersonName,
          "U_FscCode": selectedSalesCode,
          "U_Asgnby":name,
        }],
        "AIS_LED5Collection": [{
          "U_LeadId": leadId,
          "U_CoorName": name,
        }]
      };
      print('-------------data-----${data}');
      final response = await BpLeadEnquiryService.addBPEnquiry( data);

      if (response.statusCode == 201) {
        if (kDebugMode) {
        }
        await handleEnquiryLead();

      } else {
        final responseData = jsonDecode(response.body);
        _responseMessage = responseData['details']?['error']?['message']?['value'] ??
            "Failed to Lead Enquiry";
        showAlert(_responseMessage);
      }
    } catch (e) {
      _responseMessage = "Error: ${e.toString()}";
      showAlert(_responseMessage);
    }
    finally {
      setState(() {
        buttondisable = false;
      });
    }
  }


  Future<void> handleEnquiryLead() async {
    try {

      String salesPersonName = selectedSalesPerson?['Name'] ?? "";

      Map<String, String> data = {
        "leadID": leadId ?? "",
        "salespersonCode": selectedSalesCode!.toString(),
        "salespersonName": salesPersonName ?? "",
      };

      print('----------handleEnquiryLeadData------$data');
      const String username = 'admin';
      const String password = '4qa95IO9VKQkav64md3IutPEXys7InEZN9oWlkFI44r4iIINj2';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('$username:$password'))}';
      final String encodedData = data.entries
          .map((e) =>
      "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}")
          .join("&");

      print('----------encodedData------$encodedData');

      final response = await http.put(
        Uri.parse("https://sales.leisterindia.com/spring/AddEnquiry/$id"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "Authorization": basicAuth,

        },
        body: encodedData,
      );

      print('----------statusCode------${response.statusCode}');

      if (response.statusCode == 200) {
        handleLeadEnquiryNotification();
      } else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to send enquiry lead.";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending enquiry: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  Future<void> handleEnquiryLead1() async {
    try {
      final String salesPersonName = selectedSalesPerson?['Name'] ?? "";
      final String salespersonCode = selectedSalesCode?.toString() ?? "";
      final String leadID = leadId ?? "";

      if (salespersonCode.isEmpty || leadID.isEmpty) {
        showAlert("Missing salesperson or lead information.");
        return;
      }

      final Map<String, String> data = {
        "leadID": leadID,
        "salespersonCode": salespersonCode,
        "salespersonName": salesPersonName,
      };

      print('----------handleEnquiryLeadData------$data');

      const String username = 'admin';
      const String password = '4qa95IO9VKQkav64md3IutPEXys7InEZN9oWlkFI44r4iIINj2';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('$username:$password'))}';

      // ✅ Encode data for form submission
      final String encodedData = data.entries
          .map((e) =>
      "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}")
          .join("&");

      print('----------encodedData------$encodedData');

      final response = await http.put(
        Uri.parse("https://sales.leisterindia.com/spring/AddEnquiry/$id"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "Authorization": basicAuth,
        },
        body: encodedData,
      );

      print('----------statusCode------${response.statusCode}');
      print('----------responseBody------${response.body}');

      if (response.statusCode == 200) {
        handleLeadEnquiryNotification1();
      } else {
        // Handle various response errors safely
        try {
          final responseData = jsonDecode(response.body);
          _responseMessage =
              responseData['error']?['message'] ?? "Failed to send enquiry lead.";
        } catch (_) {
          _responseMessage =
          "Unexpected response: ${response.body}";
        }
        showAlert(_responseMessage);
      }
    } catch (e, stack) {
      _responseMessage = "Error while sending enquiry: ${e.toString()}";
      print(stack); // Log full stack trace for debugging
      showAlert(_responseMessage);
    }
  }

  // Future<void> handleEnquiryLead1() async {
  //   try {
  //     String salesPersonName = selectedSalesPerson?['Name'] ?? "";
  //
  //     Map<String, String> data = {
  //       "leadID": leadId ?? "",
  //       "salespersonCode": selectedSalesCode!.toString(),
  //       "salespersonName": salesPersonName ?? "",
  //     };
  //
  //     print('----------handleEnquiryLeadData------$data');
  //      const String username = 'admin';
  //      const String password = '4qa95IO9VKQkav64md3IutPEXys7InEZN9oWlkFI44r4iIINj2';
  //
  //     // ✅ Basic Authentication header
  //      final String basicAuth =
  //         'Basic ${base64Encode(utf8.encode('$username:$password'))}';
  //     String encodedData = data.entries
  //         .map((e) => "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}")
  //         .join("&");
  //
  //     print('----------encodedData------$encodedData');
  //
  //     final response = await http.put(
  //       Uri.parse("https://sales.leisterindia.com/spring/AddEnquiry/$id"),
  //       headers: {
  //         "Content-Type": "application/x-www-form-urlencoded",
  //         'Authorization': basicAuth,        },
  //       body: encodedData,
  //     );
  //
  //     print('----------statusCode------${response.statusCode}');
  //
  //     if (response.statusCode == 200) {
  //       handleLeadEnquiryNotification1();
  //     } else {
  //       final responseData = jsonDecode(response.body);
  //       _responseMessage =
  //           responseData['error']['message'] ?? "Failed to send enquiry lead.";
  //       showAlert(_responseMessage); // ❌ API failure alert
  //     }
  //   } catch (e) {
  //     _responseMessage = "Error while sending enquiry: ${e.toString()}";
  //     showAlert(_responseMessage); // ❌ Exception alert
  //   }
  // }
  Future<void> handleLeadEnquiryNotification() async {
    try {

      String salesPersonName = selectedSalesPerson?['Name'] ?? "";
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedEndDate = DateFormat("dd-MM-yyyy").parse(enddateController.text);
      String formattedEndDate = DateFormat("yyyy-MM-dd").format(parsedEndDate);
      final   data = {
        "bpCode": code ,
        "bpName": bpName,
        "leadNumber": code,
        "costCenter": usercode,
        "businessLine":businessline,
        "startDate":formattedStartDate,
        "endDate": formattedEndDate,
        "leadId": leadId,
        "source1": selectSource1,
        "source2":selectSource2,
        "salesPersonName": salesPersonName,
        "salesPersonCode": selectedSalesCode ,
        "status": "Unattended",
        "segment":selectapplication,
        "product":selectProduct
      };
      print('-------LeadEnquiryNotification-----$data');
      final response = await LeadEnquiryNotificationService.selectLeadEnquiryNotification( data);
      if (response.statusCode == 200) {
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to send enquiry lead.";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending enquiry: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  Future<void> handleLeadEnquiryNotification1() async {
    try {

      String salesPersonName = selectedSalesPerson?['Name'] ?? "";
      DateTime parsedStartDate = DateFormat("dd-MM-yyyy").parse(startdateController.text);
      String formattedStartDate = DateFormat("yyyy-MM-dd").format(parsedStartDate);
      DateTime parsedEndDate = DateFormat("dd-MM-yyyy").parse(enddateController.text);
      String formattedEndDate = DateFormat("yyyy-MM-dd").format(parsedEndDate);
      final   data = {
        "bpCode": code ,
        "bpName": bpName,
        "leadNumber": code,
        "costCenter": usercode,
        "businessLine":businessline,
        "startDate":formattedStartDate,
        "endDate": formattedEndDate,
        "leadId": leadId,
        "source1": selectSource1,
        "source2":selectSource2,
        "salesPersonName": salesPersonName,
        "salesPersonCode": selectedSalesCode ,
        "status": "Unattended",
        "segment":selectapplication,
        "product":selectProduct
      };
      print('-------LeadEnquiryNotification-----$data');


      final response = await LeadEnquiryNotificationService.selectLeadEnquiryNotification( data);
      if (response.statusCode == 200) {
        showUpdate();
      }
      else {
        final responseData = jsonDecode(response.body);
        _responseMessage =
            responseData['error']['message'] ?? "Failed to send enquiry lead.";
        showAlert(_responseMessage); // ❌ API failure alert
      }
    } catch (e) {
      _responseMessage = "Error while sending enquiry: ${e.toString()}";
      showAlert(_responseMessage); // ❌ Exception alert
    }
  }
  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success!'),
          content: Text('Lead Enquiry created successfully!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AssignedLead(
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
  Future<void> handleUpdate(cardcode) async {
    setState(() {
      buttondisable = true;
    });
    String salesPersonName = selectedSalesPerson?['Name'] ?? "";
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
          "U_LeadId": leadId,
          "U_Quation": selectQualification,
          "U_Status": "Unattended",
          "U_Stausice": formattedStatusDate,
          // "U_Reason": reasonforstatus
        }],
        "AIS_LED3Collection": [{
          "U_LeadId": leadId,
          "U_Source": 1,
          "U_Source2": "IndiaMart Buy Lead",
          "U_EmsgeCam": eMessageCompaign,
        }],
        "AIS_LED4Collection": [{
          "U_LeadId": leadId,
          "U_FscName": salesPersonName,
          "U_FscCode": selectedSalesCode,
          "U_Asgnby":name,
        }],
        "AIS_LED5Collection": [{
          "U_LeadId": leadId,
          "U_CoorName": name,

        }]
      };
      print('-------data1-----${data}');
      final response = await BpLeadEnquiryService.updatBPenquirty( cardcode, data);
      if (response.statusCode == 204) {
        print("Lead enquiry updated successfully!");
        if (mounted) {
          handleEnquiryLead1();
        }
      }
      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to Lead Enquiry.";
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
        builder: (context) => UnassignedLead(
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
            builder: (context) => UnassignedLead(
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
            'Lead Enquiry',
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
                  builder: (context) => UnassignedLead(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              ); // Navigate back to RaiseTicket and remove previous routes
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
                  cursorColor: Color(0xffB40028),
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: TextEditingController(
                    // Convert selectedRegionOption (int?) to display name
                    text: salesPersons.firstWhere(
                          (item) => item['SalesPersonCode'] == selectedSalesCode,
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
            Theme(
              data: ThemeData(
                textSelectionTheme: TextSelectionThemeData(
                  cursorColor: Color(0xffB40028),
                ),
              ),
              child: SizedBox(
                height: 53.0, // Adjust height
                child: TextField(
                  controller: regionNameController,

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
            SizedBox(
              height: 15,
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
              height: 15,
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3),
              ),
              child: DropdownButtonFormField<String>(
                value: selectSource1,
                onChanged: null,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Colors.grey, size: 30), // Lock icon
                items: source1Items.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Source1Code'],
                    child: Text(item['Source1Name']),
                  );
                }).toList(),
                hint: Text('Select Source 1'),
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(0xffE1E2E3),
              ),
              child: DropdownButtonFormField<String>(
                value: selectSource2,
                onChanged: null, // Disable dropdown
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Colors.grey, size: 30), // Lock icon
                items: source2Items.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Source2Name'],
                    child: Text(item['Source2Name']),
                  );
                }).toList(),
                hint: Text('Select Source 2'),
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
