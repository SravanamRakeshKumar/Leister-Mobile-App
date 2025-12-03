import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/BusinessPartner/BPIWAP.dart';
import 'package:leister_app/BusinessPartner/BPLeadEnquiry.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerIWAP/IWAPBottomBar.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerTab.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class BusinessPartner extends StatefulWidget {
  @override
  _BusinessPartnerState createState() => _BusinessPartnerState();
}

class _BusinessPartnerState extends State<BusinessPartner> {
  String? sessionId;
  String? role;
  String responseMessage = "";
  List<Map<String, dynamic>> businessPartner = [];
  List<dynamic> filteredBP = [];
  bool isLoading = true;
  List<Map<String, dynamic>> filteredbusinessPartner = [];
  String selectedRegionOption = '';
  List<String> regionOptions = [];

  String? salesPersonCode;
  String? regionCode;
  String? cardCode;
  String? bline;
  List<String> blinedata = [];
  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    blinedata = prefs.getStringList('blinedata') ?? [];
    bline = prefs.getString('bline') ?? '';
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    role = prefs.getString('role') ?? '';

    print('*******BPsalesPersonCode***************$salesPersonCode');

    if (role == "Admin" || role == "Lead Management") {
      print('----------------------------------------Running fetchAdminData()');
      fetchAdminData();
    } else {
      print(
          '%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%Running fetchALLData() for CardCode: $cardCode');
      fetchALLData(cardCode!);
    }
  }

  Future<void> fetchALLData(String cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      setState(() => isLoading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode =
                user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter": userReportingcode,
              "slpCode": usercode,
            };
            print('------data-----${data}');
            final response =
            await BusinessPartnerAllService.selectAllBussinessPartner(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData =
              responseBody.cast<Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          setState(() {
            businessPartner.clear();
            businessPartner.addAll(
                allSalesOpportunities); // Updated to use uniqueSalesOpportunities
            filteredbusinessPartner = List.from(businessPartner);
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }

  Future<void> fetchAdminData() async {
    try {
      final response =
      await BusinessPartnerAllService.selectAdminAllBussinessPartner();
      print('response-------------------------- ${response.statusCode}');

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        print('responseBody-------------------------- $responseBody');

        List<Map<String, dynamic>> salesData =
        List<Map<String, dynamic>>.from(responseBody);

        if (salesData.isNotEmpty) {
          setState(() {
            businessPartner.clear(); // if needed
            businessPartner.addAll(salesData);
            filteredbusinessPartner =
                List.from(businessPartner); // if filtering
            isLoading = false;
          });
          print('UI Updated: ${businessPartner.length} items');
        } else {
          setState(() => isLoading = false);
        }
      } else {
        print(
            'Failed to load business partners. Status code: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching business partner: $e');
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
    }
  }

  void handlePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }

  TextEditingController _searchController = TextEditingController();

  get allSalesOpportunities => null;

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredbusinessPartner = businessPartner;
      });
      return;
    }
    setState(() {
      // filteredbusinessPartner = businessPartner.where((BP) {
      //   final itemName = BP['CardName']?.toString().toLowerCase() ?? '';
      //   final itemCode = BP['CardCode']?.toString().toLowerCase() ?? '';
      //   return itemName.contains(query.toLowerCase()) ||
      //       itemCode.contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filteredbusinessPartner = businessPartner.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CardCode']?.toString() ?? '');
        final CustomerName = normalize(report['CardName']?.toString() ?? '');

        return CustomerCode.contains(searchQuery) ||
            CustomerName.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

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
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Business Partner',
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
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },

          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: Column(
          children: [
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
              child: SizedBox(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    filterSearchResults(value);
                  },
                  cursorColor: Color(0xffB40028),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(width: 1.0, color: Colors.white),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(width: 2.0, color: Colors.white),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(width: 2.0, color: Colors.white),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Search Code or Name',
                    hintStyle: TextStyle(
                      color: Color(0xFF686E72),
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      fontFamily: 'Poppins',
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                      onPressed:
                      clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search, color: Color(0xffB40028)),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 15,
            ),
            filteredbusinessPartner.isEmpty && !isLoading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(
                    top: 150.0), // Add margin at the top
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
                itemCount: filteredbusinessPartner.length,
                itemBuilder: (context, index) {
                  print('-----BP len---${filteredbusinessPartner}');
                  var item = filteredbusinessPartner[
                  index]; // Accessing the 'value' list inside the first element of filteredbusinessPartner
                  var cardCode =
                      item['CardCode']?.toString() ?? "null";
                  var cardName = item['CardName'] ?? "null";
                  var ContactPerson =
                      item['ContactPerson']?.toString() ?? "null";
                  var Bline = item['Bline']?.toString() ?? "null";
                  var Cellular =
                      item['Cellular']?.toString() ?? "null";
                  var slpCode = item['SlpCode']?.toString() ?? "null";
                  var source1 = item['Source1']?.toString() ?? "null";
                  var source2 = item['Source2']?.toString() ?? "null";
                  var regionName =
                      item['GroupName']?.toString() ?? "null";

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child: Card(
                      child: Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.fromLTRB(
                                0, 0, 0, 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            // Navigator.of(context)
                            // .pop(); // Close the alert
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      BusinessPartnerTab(
                                          OutstandingId: cardCode,
                                          customername: cardName)),
                              // (Route<dynamic> route) => false,
                            ); // Navigate back to RaiseTicket and remove previous routes
                          },
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => BusinessPartnerTab(
                                              OutstandingId: cardCode,
                                              customername: cardName,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.fromLTRB(23.0, 0, 0, 0),
                                        child: Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: cardName, // normal name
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
                                                text: cardCode, // only this part underlined
                                                style: const TextStyle(
                                                  color: Color(0xffB40028),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  decoration: TextDecoration.underline,
                                                  decorationColor: Color(0xffB40028),
                                                ),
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
                                  ),
                                  Container(
                                    margin: const EdgeInsets.only(right: 8.0),
                                    child: IconButton(
                                      icon: const Icon(Icons.add_ic_call, size: 20.0),
                                      color: const Color(0xff17AF1C),
                                      onPressed: () {
                                        handlePhoneCall(Cellular); // only call action
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Divider(
                                  color: Color(0xffE7E9EE),
                                  thickness: 2,
                                  height: 0),
                              // Row(
                              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              //   children: <Widget>[
                              //     Expanded(child:
                              //     Container(
                              //       margin: const EdgeInsets.fromLTRB(23.0,0, 0,0),
                              //       child: Text(  "$cardName($cardCode)",
                              //         style: TextStyle(color: Color(0xffB40028), fontSize: 16, fontWeight: FontWeight.bold,),
                              //       ),
                              //     ),
                              //     ),
                              //     Container(
                              //       margin: const EdgeInsets.fromLTRB(0.0,0, 0,0),
                              //       child:
                              //       IconButton(icon: Icon(Icons.add_ic_call, size: 20.0,), color: Color(0xff17AF1C),
                              //         onPressed: () {
                              //           handlePhoneCall(Cellular); // Call the function with the number
                              //
                              //         },
                              //       ),
                              //
                              //     ),
                              //   ],
                              // ),
                              // Column(
                              //   children: [
                              //     Divider(color: Color(0xffE7E9EE), thickness: 2,height: 0, ),
                              //   ],
                              // ),
                              SizedBox(
                                height: 10,
                              ),

                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 23.0,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                ContactPerson,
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
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                Cellular,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Mobile",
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
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                Bline,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Bline",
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
                                            CrossAxisAlignment
                                                .start,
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
                                              )
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 10),

                                Divider(
                                  color: Color(0xffE7E9EE),
                                  thickness: 2,
                                  // height: 10,
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisSize:
                                        MainAxisSize.min,
                                        children: [
                                  if (role == "Admin" ||
                                  role == "Lead Management") ...[
                                          GestureDetector(
                                            onTap: () {
                                              // Navigator.of(context).pop();
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => BPEnquiryLead(
                                                      cardName:
                                                      cardName,
                                                      id: cardName,
                                                      code: cardCode,
                                                      salesPersonCode:
                                                      slpCode
                                                          .toString(),
                                                      bline: Bline,
                                                      source1: source1
                                                          .toString(),
                                                      source2:
                                                      source2,
                                                      regionName:
                                                      regionName),
                                                ),
                                                // (Route<dynamic> route) => false,
                                              );
                                            },
                                            child: Row(
                                              children: [
                                                Text(
                                                  "Assign To Leads Enquiry",
                                                  style: TextStyle(
                                                    color: Color(
                                                        0xffB40028),
                                                    fontSize: 15,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Icon(
                                                  Icons.double_arrow,
                                                  color: Color(
                                                      0xffB40028),
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                          ),
],
                    if (role == "Admin" ||
                    role == "Lead Management") ...[                                          Container(
                                            margin:
                                            EdgeInsets.symmetric(
                                                horizontal: 16),
                                            height:
                                            20, // height of the divider
                                            width: 1,
                                            color: Colors.grey
                                                .shade400, // divider color
                                          ),
],
                                          // Button for "IWAP"
                                          GestureDetector(
                                            onTap: () {
                                              // Navigator.of(context)
                                              //     .pop();
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (context) =>
                                                      IWAPBottomBar(
                                                        code: cardCode,
                                                        name:cardName,
                                                      ),
                                                ),
                                                // (Route<dynamic> route) => false,
                                              );
                                            },
                                            child: Row(
                                              children: [
                                                Text(
                                                  "IWAP",
                                                  style: TextStyle(
                                                    color: Color(
                                                        0xffB40028),
                                                    fontSize: 15,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Icon(
                                                  Icons.double_arrow,
                                                  color: Color(
                                                      0xffB40028),
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )

                                // ),
                              ],
                            // ],
                          ),
                        ),
                      ),
                    ),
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
