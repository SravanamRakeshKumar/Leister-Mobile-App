import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Add%20Lead/AddLeadEnquiry.dart';
import 'package:leister_app/DBServices/ServiceLayerService/AddLeadService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:flutter/services.dart';
import 'package:leister_app/DBServices/StateDropdownService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/UnAssigned_Lead/UnAssignedAddLeadEnquiry.dart';
import 'package:leister_app/UnAssigned_Lead/UnAssigned_Lead.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/LeadNumberService.dart';
import 'package:flutter/foundation.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/DBServices/UserMappingService.dart';
import 'package:leister_app/DBServices/RoleService.dart';
class UnassignedAddLead extends StatefulWidget {
  final Map<String, dynamic> item;
  UnassignedAddLead({Key? key, required this.item}) : super(key: key) {
    // print("Received item: $item");
  }
  @override
  _UnassignedAddLeadState createState() => _UnassignedAddLeadState();
}
class _UnassignedAddLeadState extends State<UnassignedAddLead> {
  TextEditingController titleController = TextEditingController();
  late TextEditingController contactpersonController;
  late TextEditingController contactnumberController;
  late TextEditingController cityController;
  late TextEditingController designationController;
  late TextEditingController segmentController;
  late TextEditingController emailController;
  late TextEditingController websiteController;
  late TextEditingController address1Controller;
  late TextEditingController zipcodeController;
  TextEditingController otherscityController = TextEditingController();
  String othersCity='';
  // Editable flags
  late bool isTitleEditable;
  late bool isContactPersonEditable;
  late bool isContactNumberEditable;
  late bool isRequirementsEditable;
  late bool isCityEditable;
  late bool isCompanyNameEditable;
  late bool isSecondaryNumberEditable;
  late bool isDesignationEditable;
  late bool isSegmentEditable;
  late bool isEmailEditable;
  late bool isWebsiteEditable;
  late bool isAddress1Editable;
  late bool isAddress2Editable;
  late bool isZipcodeEditable;
  String? salesPersonCode;
  String? regionCode;
  String? bline;
  String? region;
  String? cardCode;
  String? uniqueQueryId;
  String? role;  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    region = prefs.getString('region') ?? '';
    role = prefs.getString('role') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchBusinessLine(cardCode!);

  }
  String? selectState;
  List<Map<String, dynamic>> stateItems = [];
  List<Map<String, dynamic>> filteredstateItems = [];
  List<Map<String, dynamic>> filteredCities = [];

  List<Map<String, dynamic>> stateData = [];
  List<Map<String, dynamic>> matchstateItems = [];
  List<Map<String, dynamic>> cityItems = [];

  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    salesPersonCode = prefs.getString('salesPersonCode');

    print('--------------Phone1----Phone${companynameController.text}');
    fetchSource1();
    fetchIndustry();
    fetchCity();
    fetchSalesPersons();

  }
  String? leadNumber;
  Future<void> fetchUserFlutter() async {
    try {
      final response = await LeadNumberService.selectLeadNumber();
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        setState(() {
          leadNumber = responseData[0]['FullDocNum'];
        });
      }
      else {
        print('Failed to retrieve inspection reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving inspection reports: $error');
    }
  }

  TextEditingController newsource2Controller = TextEditingController();
  String newsource2 = '';
  int? selectedRegionOption;
  String ?selectRegionName;
  List<Map<String, dynamic>> regionOptions = [];
  List<Map<String, dynamic>>filterregionOptions = [];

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
  Future<void> fetchSource2( String selectedSource1) async {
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
  String selectBpCity="";
  String selectBpState="";
  String? selectCity;
  Future<void> fetchRegionAginstState(selectRegionName) async {
    try {
      final data = {
        "GroupName": [selectRegionName],
      };


      final response = await StateDropdownService.selectState(data);


      if (response.statusCode == 200) {
        final List<dynamic> responseBody = jsonDecode(response.body);

        setState(() {
          filteredstateItems = List<Map<String, dynamic>>.from(responseBody);
        });

      } else {
        print('Failed to retrieve states: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving states: $error');
    }
  }

  Future<void> loadStateData(selectedCostCenter, selectRegionName) async {
    await fetchAllStateData(selectedCostCenter);
    await fetchRegionAginstState(selectRegionName);
    findMatchedStates(); // 🔹 Call intersection logic here
  }

  void findMatchedStates() {
    print("🔍 Running findMatchedStates...");
    print("📥 stateData: $stateData");
    print("📥 filteredstateItems: $filteredstateItems");

    // 🔹 Normalize function for clean comparison
    String normalize(dynamic value) {
      if (value == null) return '';
      return value.toString().trim().toLowerCase();
    }

    // 🧠 Find intersection based on StateCode or StateName
    final matched = stateData.where((state) {
      final stateCode = normalize(state['StateCode']);
      final stateName = normalize(state['StateName']);

      final hasMatch = filteredstateItems.any((regionState) {
        final regionCode = normalize(regionState['StateCode']);
        final regionName = normalize(regionState['StateName']);
        final codeMatch = regionCode == stateCode;
        final nameMatch = regionName == stateName;

        if (codeMatch || nameMatch) {
          print("✅ Match Found → State: $stateName ($stateCode)");
        }
        return codeMatch || nameMatch;
      });

      if (!hasMatch) {
        print("❌ No Match → State: $stateName ($stateCode)");
      }

      return hasMatch;
    }).toList();

    setState(() {
      matchstateItems = matched;
    });

    print("🎯 Final Matched State Items: $matchstateItems");
    print("✅ Total Matches: ${matchstateItems.length}");
  }

  Future<void> fetchCity() async {
    try {
      final response = await DropdownService.selectAddLeadCityDropdown();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {

            cityItems = [
              {"City": "Other", "StateCode": 1, "StateName": "Other"},
              ...data['value'].map<Map<String, dynamic>>((item) => {
                "City": item['City'] ?? '',
                "StateCode": item['StateCode'] ?? '',
                "StateName": item['StateName'] ?? '',
              }).toList(),
            ];
          });
        }
      }

    } catch (error) {
      print('Error fetching cities: $error');
    }
  }
  void filterCitiesByState(String stateCode) {
    setState(() {
      // Filter cities matching the selected state
      final matchingCities = cityItems.where((city) => city['StateCode'].toString() == stateCode).toList();

      // Always add "Others" at the beginning
      filteredCities = [
        {"City": "Other", "StateCode": 1, "StateName": "Other"},
        ...matchingCities,
      ];

      selectCity = null; // Reset city selection
    });
  }

  List<Map<String, dynamic>> salesPersons = [];
  Map<String, dynamic>? selectedSalesPerson;
  int? selectedSalesCode;
  String? selectedCostCenter;
  String usercode = "";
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
  String? industry;
  List<Map<String, dynamic>> IndustryItems = [

  ];
  Future<void> fetchIndustry() async {
    try {
      final response = await DropdownService.selectIndustryDropdown();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            IndustryItems = [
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
  //filed variable
  String title = '';
  String contactperson = '';
  String contactnumber = '';
  String servicelandmark = '';

  String requirements = '';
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
  String companyNameError='';
  String regionError = '';
  String source1Error = '';
  String source2Error = '';
  String stateError = '';
  String cityError = '';
  //Fielkd Controller
  TextEditingController secondarynumberController = TextEditingController();
  TextEditingController requirementsController = TextEditingController();
  TextEditingController companynameController = TextEditingController();
  TextEditingController designnationController = TextEditingController();
  TextEditingController address2Controller = TextEditingController();
  String salespersonError = "";
  String secondarynumberErrOr = "";
  String address1Error='';
  String zipcodeError='';
  void handleSubmit() {
    setState(() {
      if (selectedSalesCode == null) {
        salespersonError = 'Please Select Sales Person';
      }
      if (contactpersonController.text.isEmpty) {
        contactpersonError = 'Please Enter Contact Person';
      }
      // if (secondarynumberController.text.isEmpty) {
      //   secondarynumberErrOr = 'Please Enter Mobile Number';
      // } else if (!RegExp(r'^\d{10}$').hasMatch(secondarynumberController.text)) {
      //   secondarynumberErrOr = 'Mobile Number should be 10 digits';
      // }
      if (contactnumberController.text.isEmpty) {
        contactnumberError = 'Please Enter Contact Number';
      }
      // else if (!RegExp(r'^\d{10}$').hasMatch(contactnumberController.text)) {
      //   contactnumberError = 'Contact Number should be 10 digits';
      // }
      if (businessline== null || businessline!.isEmpty) {
        businesslineError = 'Please Select Business Line';
      }
      if (requirementsController.text.isEmpty) {
        requirementsError ='Please Enter Requirements';
      }
      if (selectedRegionOption == null) {
        regionError = 'Please Select Region';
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
          source2Error = '';
        }
      }
      if (selectState == null || selectState!.isEmpty) {
        stateError = 'Please Select State';
      }
      if (selectCity == null) {
        cityError = 'Please Select City';
      }
      if (address1Controller.text.isEmpty) {
        address1Error ='Please Enter Block';
      }
      if (zipcodeController.text.isEmpty) {
        zipcodeError ='Please Enter Zipcode';
      }
      else if (!RegExp(r'^\d{6}$').hasMatch(zipcodeController.text)) {
        zipcodeError = 'Zipcode should be 6 digits';
      }
      if (companynameController.text.isEmpty) {
        companyNameError ='Please Enter Company Name';
      }
    });

    if (salespersonError!= null &&
        contactpersonError.isEmpty &&
        contactnumberError.isEmpty &&
        requirementsError!= null&&
        businesslineError.isEmpty &&
        regionError.isEmpty &&
        source1Error!= null&&
        source2Error!= null&&
        stateError.isEmpty&&
        cityError.isEmpty &&

        companyNameError.isEmpty
        &&
        address1Error.isEmpty
        &&
        zipcodeError.isEmpty
    )
    {
      handleAdd();

      // showCustomAlert();
    }
  }

  String responseMessage = "";

  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            ' Lead created successfully!',
            style: TextStyle(
              color: Colors.black,
              fontSize: 15, // Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: showCustomAlert,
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
  void showCustomAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text("Success!"),
          content: Text("Lead exists, navigating to Lead Enquiry...",
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                final String cardNameValue = companynameController.text.isNotEmpty
                    ? companynameController.text
                    : (contactpersonController.text.isNotEmpty ? contactpersonController.text : '');

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => UnAssignedAddLeadEnquiry(
                        cardName: cardNameValue,
                        code: leadNumber ?? '',
                        source1: selectSource1 ?? '',
                        source2: selectSource2 ?? '',
                        salesaPerson: selectedSalesCode?.toString() ?? '',
                        bline: businessline ?? '',
                        id:uniqueQueryId??'',
                        regionName:selectRegionName??''
                    ),
                  ),
                      (Route<dynamic> route) => false,
                );

              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                ),
              ),
            ),
            TextButton(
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
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                ),
              ),
            ),
          ],

        );
      },
    );
  }
  String _responseMessage = "";
  String getLast10Digits(String mobileNumber) {
    // Remove non-numeric characters
    String cleanedNumber = mobileNumber.replaceAll(RegExp(r'\D'), '');

    // Ensure we have at least 10 digits
    return cleanedNumber.length > 10
        ? cleanedNumber.substring(cleanedNumber.length - 10)
        : cleanedNumber;
  }
  List<Map<String, dynamic>> filteredSalesPersons = []; // Filtered list for dropdown

  Future<void> fetchBusinessLine(usercode) async {
    try {
      final response = await UserMappingService.selectusermaping(usercode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];
        List<Map<String, String>> bopts = [];
        if (rules['U_BLine'] != null) {
          bopts = List<String>.from(rules['U_BLine'])
              .map((v) => {"label": v, "value": v})
              .toList();
        }
        setState(() {
          businesslineItems = bopts;
          businessline = "";
          selectState = "";
          filteredSalesPersons = [];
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
  Future<void> fetchState() async {
    try {
      final response = await DropdownService.selectstate();
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data.containsKey('value') && data['value'] is List) {
          setState(() {
            stateItems = [
              ...data['value']
                  .map<Map<String, dynamic>>((item) => {
                "StateCode": item['StateCode'],
                "StateName": item['StateName'],
              })
                  .toList()
            ];

          });
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }
  Future<void> fetchAllStateData(selectedCostCenter) async {
    try {
      final response = await UserMappingService.selectusermaping(selectedCostCenter);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];
        // 🔹 Build Region Options
        List<Map<String, dynamic>> rOpts = [];
        String normalize(String s) =>
            s.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
        if (rules['State'] != null && stateItems.isNotEmpty) {
          rOpts = List<String>.from(rules['State'])
              .map<Map<String, dynamic>?>((name) {
            final match = stateItems.firstWhere(
                  (region) =>
              normalize(region['StateCode'].toString()) ==
                  normalize(name.toString()),
              orElse: () => {},
            );

            if (match.isNotEmpty) {
              return {
                'StateName': match['StateName'],
                'StateCode': match['StateCode'],
              };
            }
            return null;
          }).whereType<Map<String, dynamic>>().toList();
        }

        setState(() {
          stateData = rOpts;
          selectState = null;

        });
      }
    } catch (err) {
      print("❌ Error loading user mapping rules: $err");
    }
  }
  Future<void> fetchAllRegionData(selectedCostCenter) async {
    try {
      final response = await UserMappingService.selectusermaping(selectedCostCenter);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rules = data['rules'];
        // 🔹 Build Region Options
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
          selectedRegionOption = null;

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
        print("============ Bline Data ============ $data");

        // Example: ["LI-0002", "LI-0236", "LI-0221", ...]
        List<String> allowedCostCenters = List<String>.from(data);

        // 🔥 Filter salesPersons based on CostCenter
        final filtered = salesPersons
            .where((sp) => allowedCostCenters.contains(sp['costCenter']))
            .toList();

        print("✅ Filtered SalesPersons: $filtered");

        setState(() {
          filteredSalesPersons = filtered;
        });
      }
    } catch (error) {
      print('Error: $error');
    }
  }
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

  bool buttondisable = false;
  Future<void> handleAdd() async {
    setState(() {
      buttondisable = true;
    });
    try {
      final selectedCityToSend = (selectCity == "Other") ? othersCity : selectCity;

      final data = {
        "Series": 4445,
        "CardCode": leadNumber,
        "CardName": companynameController.text.isNotEmpty ? companynameController.text: contactpersonController.text,
        "CardType": "L",
        "GroupCode": selectedRegionOption,
        "Phone1":  contactnumberController.text,
        "Cellular":secondarynumberController.text.isNotEmpty ? secondarynumberController.text:contactnumberController.text,
        "EmailAddress":emailController.text,
        "U_Source_e1": 1,
        "U_Source_e2": "IndiaMart Buy Lead",
        "SalesPersonCode":selectedSalesCode,
        "U_BLine": businessline,
        "BPAddresses": [
          {
            "AddressName":contactpersonController.text,
            "AddressType": "bo_BillTo",
            "Block": (address1Controller.text.length > 95 ? address1Controller.text.substring(0, 95) : address1Controller.text),
            "Street": address2Controller.text.length > 95 ? address2Controller.text.substring(0, 95) : address2Controller.text,
            "City": selectedCityToSend,
            "State": selectState,
            "ZipCode":zipcodeController.text,
            "Country": "IN",
          },
          {
            "AddressName":contactpersonController.text,
            "AddressType": "bo_ShipTo",
            "Block": (address1Controller.text.length > 95 ? address1Controller.text.substring(0, 95) : address1Controller.text),
            "Street": address2Controller.text.length > 95 ? address2Controller.text.substring(0, 95) : address2Controller.text,
            "City": selectedCityToSend,
            "State": selectState,
            "ZipCode":zipcodeController.text,
            "Country": "IN",
          }
        ],
        "ContactEmployees": [
          {
            "Name":contactpersonController.text,
            "Title": title,
            "Position": designnation,
            "MobilePhone":secondarynumberController.text.isNotEmpty ? secondarynumberController.text : contactnumberController.text,
            "E_Mail": emailController.text
          }
        ],

      };
      print('-------UNassigned datas--------${data}');
      final response = await AddleadService.addLead(data);
      if (response.statusCode == 201) {
        if (kDebugMode) {
        }
        showCustomDialog();
      }
      else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
              "Failed to update Add Lead.";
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
  // Future<void> handleAdd() async {
  //   setState(() {
  //     buttondisable = true;
  //   });
  //   try {
  //     final selectedCityToSend = (selectCity == "Other") ? othersCity : selectCity;
  //
  //     final data = {
  //       "Series": 4445,
  //       "CardCode": leadNumber,
  //       "CardName":
  //       // (widget.item['SENDER_COMPANY'] != null && widget.item['SENDER_COMPANY'].isNotEmpty)
  //       //     ? widget.item['SENDER_COMPANY']
  //       //     : (widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].isNotEmpty)
  //       //     ? widget.item['SENDER_NAME']
  //       //     :
  //       companynameController.text,
  //       "CardType": "L",
  //       "GroupCode": selectedRegionOption,
  //       "Phone1": (widget.item['SENDER_MOBILE'] != null && widget.item['SENDER_MOBILE'].isNotEmpty)
  //           ? getLast10Digits(widget.item['SENDER_MOBILE'])
  //           : getLast10Digits(contactnumber),
  //       "Cellular": (widget.item['SENDER_PHONE'] != null && widget.item['SENDER_PHONE'].isNotEmpty)
  //           ? getLast10Digits(widget.item['SENDER_PHONE'])
  //           : (secondarynumber != null && secondarynumber.isNotEmpty)
  //           ? getLast10Digits(secondarynumber)
  //           : (widget.item['SENDER_MOBILE'] != null && widget.item['SENDER_MOBILE'].isNotEmpty)
  //           ? getLast10Digits(widget.item['SENDER_MOBILE'])
  //           : getLast10Digits(contactnumber),
  //
  //       "EmailAddress": (widget.item['SENDER_EMAIL'] != null && widget.item['SENDER_EMAIL'].isNotEmpty)
  //           ? widget.item['SENDER_EMAIL']
  //           : email,
  //       // "Website": (widget.item['RECEIVER_CATALOG'] != null && widget.item['RECEIVER_CATALOG'].isNotEmpty)
  //       //     ? (widget.item['RECEIVER_CATALOG'].length > 10
  //       //     ? widget.item['RECEIVER_CATALOG'].substring(0, 10)
  //       //     : widget.item['RECEIVER_CATALOG'])
  //       //     : (website.length > 10 ? website.substring(0, 10) : website),
  //       "U_Source_e1": 1,
  //       "U_Source_e2": "IndiaMart Buy Lead",
  //       // "SalesPersonCode": salesPersonCode,
  //               "SalesPersonCode":selectedSalesCode,
  //       "U_BLine": businessline,
  //       // "U_INDUS":industry,// Modify business line if required
  //       "BPAddresses": [
  //         {
  //           "AddressName":  (widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].isNotEmpty)
  //               ? widget.item['SENDER_NAME']
  //               : contactperson,
  //           "AddressType": "bo_BillTo",
  //           "Block": (widget.item['SENDER_ADDRESS'] != null && widget.item['SENDER_ADDRESS'].isNotEmpty)
  //               ? (widget.item['SENDER_ADDRESS'].length > 95
  //               ? widget.item['SENDER_ADDRESS'].substring(0, 95)
  //               : widget.item['SENDER_ADDRESS'])
  //               : (address1.length > 95 ? address1.substring(0, 95) : address1),
  //           "Street": address2.length > 95 ? address2.substring(0, 95) : address2,
  //           "City": selectedCityToSend,
  //           "State": selectState,
  //           "ZipCode": (widget.item['SENDER_PINCODE'] != null && widget.item['SENDER_PINCODE'].isNotEmpty)
  //               ? widget.item['SENDER_PINCODE']
  //               : zipcode,
  //           "Country": "IN",
  //         },
  //         {
  //           "AddressName":  (widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].isNotEmpty)
  //               ? widget.item['SENDER_NAME']
  //               : contactperson,
  //           "AddressType": "bo_ShipTo",
  //           "Block": (widget.item['SENDER_ADDRESS'] != null && widget.item['SENDER_ADDRESS'].isNotEmpty)
  //               ? (widget.item['SENDER_ADDRESS'].length > 95
  //               ? widget.item['SENDER_ADDRESS'].substring(0, 95)
  //               : widget.item['SENDER_ADDRESS'])
  //               : (address1.length > 95 ? address1.substring(0, 95) : address1),
  //           "Street": address2.length > 95 ? address2.substring(0, 95) : address2,            "City": selectCity,
  //           "City":selectedCityToSend,
  //           "State": selectState,
  //           "ZipCode": (widget.item['SENDER_PINCODE'] != null && widget.item['SENDER_PINCODE'].isNotEmpty)
  //               ? widget.item['SENDER_PINCODE']
  //               : zipcode,
  //           "Country": "IN",
  //         }
  //       ],
  //       "ContactEmployees": [
  //         {
  //           "Name": (widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].isNotEmpty)
  //               ? widget.item['SENDER_NAME']
  //               : contactperson,
  //           "Title": title,
  //           "Position": designnation,
  //           "MobilePhone":(widget.item['SENDER_PHONE'] != null && widget.item['SENDER_PHONE'].isNotEmpty)
  //               ? getLast10Digits(widget.item['SENDER_PHONE'])
  //               : (secondarynumber != null && secondarynumber.isNotEmpty)
  //               ? getLast10Digits(secondarynumber)
  //               : (widget.item['SENDER_MOBILE'] != null && widget.item['SENDER_MOBILE'].isNotEmpty)
  //               ? getLast10Digits(widget.item['SENDER_MOBILE'])
  //               : getLast10Digits(contactnumber),
  //           "E_Mail": email
  //         }
  //       ],
  //
  //     };
  //     print('-------UNassigned datas--------${data}');
  //     // final response = await AddleadService.addLead(data);
  //     // if (response.statusCode == 201) {
  //     //   if (kDebugMode) {
  //     //   }
  //     //   showCustomDialog();
  //     // }
  //     // else {
  //     //   final responseData = jsonDecode(response.body);
  //     //   setState(() {
  //     //     _responseMessage = responseData['details']?['error']?['message']?['value'] ??
  //     //         "Failed to update Add Lead.";
  //     //   });
  //     //   print("Error Response Message: $_responseMessage");
  //     //   showAlert(_responseMessage);
  //     // }
  //   } catch (error) {
  //     setState(() {
  //       _responseMessage = "Error: ${error.toString()}";
  //     });
  //     showAlert(_responseMessage); // Show error message properly
  //   }
  //   finally {
  //     setState(() {
  //       buttondisable = false;
  //     });
  //   }
  // }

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
  String formatMobileNumber(dynamic number) {
    if (number == null) return '';
    String numString = number.toString().replaceAll(RegExp(r'\D'), ''); // remove +, -, spaces

    if (numString.length > 10) {
      return numString.substring(numString.length - 10); // get last 10 digits
    }
    return numString; // return as is
  }

  @override
  void initState() {
    super.initState();
    fetchRegion();
    fetchState();
    fetchUserFlutter();
    loadUserData();
    getSessionId();


    // contactnumberController = TextEditingController(text: widget.item['SENDER_MOBILE'] ?? '');
    companynameController = TextEditingController(text: widget.item['SENDER_COMPANY'] ?? '');
    // secondarynumberController = TextEditingController(text: widget.item['SENDER_PHONE'] ?? '');
    contactnumberController = TextEditingController(
      text: formatMobileNumber(widget.item['SENDER_MOBILE']),
    );

    secondarynumberController = TextEditingController(
      text: formatMobileNumber(widget.item['SENDER_PHONE']),
    );

    uniqueQueryId=widget.item['UNIQUE_QUERY_ID'] ;
    print("***uniqueQueryId******${uniqueQueryId}******");
    selectBpCity = widget.item['SENDER_CITY'] ?? '';
    selectBpState = widget.item['SENDER_STATE'] ?? '';

    contactpersonController = TextEditingController(text: widget.item['SENDER_NAME'] ?? '');

    emailController = TextEditingController(text: widget.item['SENDER_EMAIL'] ?? '');
    websiteController = TextEditingController(text: widget.item['RECEIVER_CATALOG'] ?? '');
    address1Controller = TextEditingController(text: widget.item['SENDER_ADDRESS'] ?? '');
    zipcodeController = TextEditingController(text: widget.item['SENDER_PINCODE'] ?? '');

    isTitleEditable = widget.item['SENDER_COMPANY'] != null && widget.item['SENDER_COMPANY'].isNotEmpty;
    isContactPersonEditable = widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].isNotEmpty;
    isContactNumberEditable = widget.item['SENDER_MOBILE'] != null && widget.item['SENDER_MOBILE'].isNotEmpty;
    isEmailEditable = widget.item['SENDER_EMAIL'] != null && widget.item['SENDER_EMAIL'].isNotEmpty;
    isSecondaryNumberEditable = widget.item['SENDER_PHONE'] != null && widget.item['SENDER_PHONE'].isNotEmpty;

    isWebsiteEditable = widget.item['RECEIVER_CATALOG'] != null && widget.item['RECEIVER_CATALOG'].isNotEmpty;
    isAddress1Editable = widget.item['SENDER_ADDRESS'] != null && widget.item['SENDER_ADDRESS'].isNotEmpty;
    isCityEditable = widget.item['SENDER_CITY'] != null && widget.item['SENDER_CITY'].isNotEmpty;
    isZipcodeEditable = widget.item['SENDER_PINCODE'] != null && widget.item['SENDER_PINCODE'].isNotEmpty;
    final hasName = widget.item['SENDER_NAME'] != null && widget.item['SENDER_NAME'].toString().isNotEmpty;
    final hasCompany = widget.item['SENDER_COMPANY'] != null && widget.item['SENDER_COMPANY'].toString().isNotEmpty;

    if (!hasName && !hasCompany) {
      isContactPersonEditable = true;
      isCompanyNameEditable = true;
    } else if (!hasName) {
      isContactPersonEditable = true;
    } else if (!hasCompany) {
      isCompanyNameEditable = true;
    }
    if (selectedCostCenter != null && selectRegionName != null) {
      loadStateData(selectedCostCenter!, selectRegionName);
    }
    print('---------companynameController---${companynameController.text}');

  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Navigate to OutStandingView and remove previous routes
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
          title: const Text(
            'Add Lead (BP)',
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
            const Align(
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
            const SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: const TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      controller: TextEditingController(
                          text: leadNumber), // Bind the leadNumber here
                      onChanged: (value) {
                        setState(() {
                          leadNumber = value;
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
                      readOnly:
                      true, // Keep it read-only if you don't want the user to modify it
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(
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
                      controller: companynameController,
                      onChanged: (value) {
                        setState(() {
                          companyname=value;
                          companyNameError="";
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
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Title', // Default style applied here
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
                      controller: titleController,
                      onChanged: (value) {
                        setState(() {
                          title = value;
                          titleError = ''; // Display error message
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
                  titleError, // Display error message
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
                  text: 'Contact Person', // Default style applied here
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

                    /// Change cursor color to green
                  )),
              child: SizedBox(
                height: 75.0, // Adjust the height of TextField
                child: Column(
                  // Use a column to have multiple children
                  children: [
                    TextField(
                      controller: contactpersonController,
                      onChanged: (value) {
                        setState(() {
                          contactperson = value;
                          contactpersonError = '';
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
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Contact Number', // Default style applied here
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
                height: 75.0, // Adjust the height of TextField
                child: Column(
                  // Use a column to have multiple children
                  children: [
                    TextField(
                      controller: contactnumberController,
                      onChanged: (value) {
                        setState(() {
                          contactnumber = value;
                          contactnumberError = '';
                        });
                      },
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                            10), // Limit to 10 characters
                        FilteringTextInputFormatter
                            .digitsOnly, // Allow only digits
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
                    Padding(
                      padding: EdgeInsets.only(left: 10), // Add left margin
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          contactnumberError, // Display error message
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
                  text: 'Mobile Number', // Default style applied here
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
                      controller: secondarynumberController,
                      onChanged: (value) {
                        setState(() {
                          secondarynumber = value;
                          secondarynumberErrOr="";
                        });
                      },
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                            10), // Limit to 10 characters
                        FilteringTextInputFormatter
                            .digitsOnly, // Allow only digits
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
                  secondarynumberErrOr , // Display error message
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
                  text: 'Designation', // Default style applied here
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
                      controller: designnationController,
                      onChanged: (value) {
                        setState(() {
                          designnation = value;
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
            SizedBox(
              height: 10,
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
                      filteredstateItems = [];
                      selectState = null;
                      filteredCities = [];
                      selectCity = null;// 🔥 reset object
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
                      filteredstateItems = [];
                      selectState = null;
                      filteredCities = [];
                      selectCity = null;
                    }
                    // print('----------selectedCostCenter-------------${selectedCostCenter}');
                    salespersonError = "";
                  });
                  fetchAllRegionData(selectedCostCenter!);
                  fetchAllStateData(selectedCostCenter!);// wait until regionOptions is ready
                  if (selectedCostCenter != null && selectRegionName != null) {
                    loadStateData(selectedCostCenter!, selectRegionName!);
                  }// wait until regionOptions is ready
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
            SizedBox(
              height: 10,
            ),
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
              child:DropdownButtonFormField<int>(
                value: selectedRegionOption,
                onChanged: (int? newValue) {
                  setState(() {
                    selectedRegionOption = newValue;
                    regionError = '';

                    final Map<String, dynamic> selectedOption =
                    filterregionOptions.firstWhere(
                          (option) =>
                      int.tryParse(option['value'].toString()) == selectedRegionOption,
                      orElse: () => <String, dynamic>{}, // always returns a map
                    );

                    selectRegionName = selectedOption['label']?.toString() ?? '';
                    filteredstateItems = [];
                    selectState = null;
                    filteredCities = [];
                    selectCity = null;
                    print("👉 Selected Code: $selectedRegionOption");
                    print("👉 Selected Name: $selectRegionName");
                  });

                  // if (selectRegionName.isNotEmpty) {
                  fetchRegionAginstState(selectRegionName);
                  loadStateData(selectedCostCenter!, selectRegionName);
                  // }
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
                  text: 'Email', // Default style applied here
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
                      controller: emailController,
                      // readOnly: isEmailEditable,
                      onChanged: (value) {
                        setState(() {
                          email = value;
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
            SizedBox(
              height: 10,
            ),

            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Block', // Default style applied here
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
                      controller: address1Controller,
                      // readOnly: isAddress1Editable,
                      onChanged: (value) {
                        setState(() {
                          address1 = value;
                          address1Error="";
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
                  address1Error, // Display error message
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
                  text: 'Street', // Default style applied here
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
                      controller: address2Controller,
                      onChanged: (value) {
                        setState(() {
                          address2 = value;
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
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'State', // Default style applied here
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
                  color: Color(0xffE1E2E3), // Gray background color
                ),
                child:        DropdownButtonFormField<String>(
                  value: selectState != "" ? selectState : null,
                  onChanged: (String? newValue) {
                    setState(() {
                      selectState = newValue ?? "";
                      stateError = '';

                    });
                    filterCitiesByState(newValue!);
                  },
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                  items: matchstateItems.map((option) {
                    return DropdownMenuItem<String>(
                      value: option['StateCode'],
                      child: Text(option['StateName'] ?? ''),
                    );
                  }).toList(),
                  hint: Text('Select State'),
                )
            ),
            if (selectBpState != null && selectBpState!.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 10),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text.rich(
                    TextSpan(
                      text: 'Ref : ',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                      children: [
                        TextSpan(
                          text: selectBpState!,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  stateError, // Display error message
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
                  text: 'City', // Default style applied here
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
                color: Color(0xffE1E2E3), // Gray background color
              ),
              child: DropdownButtonFormField<String>(
                value: selectCity,
                isExpanded: true, // Ensures text and icon are properly aligned
                icon: Padding(
                  padding: EdgeInsets.only(right: 0), // Adjust right spacing
                  child: Icon(Icons.arrow_drop_down,
                      color: Color(0xffB40028), size: 30),
                ),
                onChanged: (String? newValue) {
                  setState(() {
                    selectCity = newValue;
                    cityError ="";
                    // Reset error message when a selection is made
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: filteredCities.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['City'] ?? '',
                    child: Text(item['City'] ?? ''),
                  );
                }).toList(),
                hint: Text('Select City'),
              ),
            ),
            if (selectCity == "Other") ...[
              SizedBox(height: 20,),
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
                        controller: otherscityController,
                        onChanged: (value) {
                          setState(() {
                            othersCity = value;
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
                            hintText: "Enter City"
                        ),

                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (selectBpCity != null && selectBpCity!.isNotEmpty)
              Container(
                margin:  EdgeInsets.only(top: 10),
                child:             Align(
                  alignment: Alignment.topLeft,
                  child: Text.rich(
                    TextSpan(
                      text: 'Ref : ', // Default style applied here
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                      children: [
                        TextSpan(
                          text: selectBpCity, // Different style for the asterisk
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(left: 10), // Add left margin
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  cityError, // Display error message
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
                  text: 'Zipcode', // Default style applied here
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
                      controller: zipcodeController,
                      // readOnly: isZipcodeEditable,
                      onChanged: (value) {
                        setState(() {
                          zipcode = value;
                          zipcodeError="";
                        });
                      },
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                            6), // Limit to 10 characters
                        FilteringTextInputFormatter
                            .digitsOnly, // Allow only digits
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
                  zipcodeError, // Display error message
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            // SizedBox(height: 10,),
            // Align(
            //   alignment: Alignment.topLeft,
            //   child: Text.rich(
            //     TextSpan(
            //       text: 'Industry', // Default style applied here
            //       style: TextStyle(
            //         fontSize: 15,
            //         color: Colors.black,
            //         fontFamily: 'Poppins',
            //       ),
            //     ),
            //   ),
            // ),
            // SizedBox(
            //   height: 5,
            // ),
            // Container(
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(10.0),
            //     color: Color(0xffE1E2E3),
            //   ),
            //   child: DropdownButtonFormField<String>(
            //     value: industry,
            //     onChanged: (String? newValue) {
            //       setState(() {
            //         industry = newValue;
            //       });
            //     },
            //     decoration: InputDecoration(
            //       border: InputBorder.none,
            //       contentPadding:
            //       EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //     ),
            //     icon: Icon(Icons.arrow_drop_down,
            //         color: Color(0xffB40028), size: 30),
            //     items: IndustryItems.map((Map<String, dynamic> item) {
            //       return DropdownMenuItem<String>(
            //         value: item['Code'] ?? '',
            //         child: Text(item['Name'] ?? ''),
            //       );
            //     }).toList(),
            //     hint: Text('Select Industry'),
            //   ),
            // ),

            SizedBox(
              height: 25,
            ),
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
