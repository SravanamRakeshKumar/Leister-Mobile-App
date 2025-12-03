//
//
// import 'package:flutter/material.dart';
// import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
// import 'package:leister_app/DBServices/UnassignedLeadService.dart';
// import 'package:leister_app/Dashboard.dart';
// import 'package:leister_app/UnAssigned_Lead/EnquiryLead.dart';
// import 'package:leister_app/UnAssigned_Lead/UnAssignedAddLead.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'dart:convert';
// import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
// import 'package:intl/intl.dart';
//
// class UnassignedLead extends StatefulWidget {
//   @override
//   _UnassignedLeadState createState() => _UnassignedLeadState();
// }
//
// class _UnassignedLeadState extends State<UnassignedLead> {
//   //Api Call
//   String _responseMessage = '';
//   // String? sessionId;
//   bool isLoading = true;
//   List<Map<String, dynamic>> unassignedData = [];
//   List<Map<String, dynamic>> filteredunassigned = [];
//   TextEditingController _searchController = TextEditingController();
//   Future<void> selectData() async {
//     setState(() {
//       isLoading = true;
//     });
//
//     try {
//       final response = await UnassignLeadService.selectUnassignedLeads();
//       if (response.statusCode == 200) {
//         var responseBody = jsonDecode(response.body);
//         List<Map<String, dynamic>> tempData = responseBody.cast<Map<String, dynamic>>();
//
//         // ✅ Sort descending by 'QUERY_TIME'
//         tempData.sort((a, b) {
//           DateTime dateA = DateTime.parse(a['QUERY_TIME']);
//           DateTime dateB = DateTime.parse(b['QUERY_TIME']);
//           return dateB.compareTo(dateA); // descending
//         });
//
//         setState(() {
//           unassignedData = tempData;
//           filteredunassigned = tempData;
//         });
//
//         // ✅ Optional: print sorted data
//         for (var item in unassignedData) {
//           print(item['QUERY_TIME']);
//         }
//       } else {
//         print("Failed to fetch data: ${response.statusCode}");
//       }
//     } catch (error) {
//       print('Exception occurred while retrieving activity reports: $error');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   void filterSearchResults(String query) {
//     if (query.isEmpty) {
//       setState(() {
//         filteredunassigned = unassignedData;
//       });
//       return;
//     }
//     setState(() {
//       filteredunassigned = unassignedData.where((activity) {
//         final itemName = activity['SENDER_COMPANY']?.toString().toLowerCase() ?? '';
//         final itemCode = activity['UNIQUE_QUERY_ID']?.toString().toLowerCase() ?? '';
//         return itemName.contains(query.toLowerCase()) ||
//             itemCode.contains(query.toLowerCase());
//       }).toList();
//     });
//   }
//   void clearSearch() {
//     _searchController.clear();
//     filterSearchResults('');
//   }
//   @override
//   void initState() {
//     super.initState();
//     loadUserData();
//   }
//   //String? sessionId;
//   String responseMessage = "";
//   String? salesPersonCode;
//   String? regionCode;
//   String? bline;
//   String? region;
//   List<String> blinedata = [];
//   void loadUserData() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     bline = prefs.getString('bline') ?? '';
//     regionCode = prefs.getString('regionCode') ?? '';
//     salesPersonCode = prefs.getString('salesPersonCode') ?? '';
//     region = prefs.getString('region') ?? '';
//     fetchSalesName();
//     selectBPData();
//
//   }
//   String? salesPersonName; // Stores the corresponding SalesPerson Name
//   List<Map<String, dynamic>> salesPersonItems = []; // Stores SalesPerson list
//
//   Future<void> fetchSalesName() async {
//     try {
//       final response = await DropdownService.selectSalesperson();
//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//         if (data.containsKey('value') && data['value'] is List) {
//           List<Map<String, dynamic>> salesPersons = data['value']
//               .where((item) => item['SalesPersonCode'] != null) // Remove null codes
//               .map<Map<String, dynamic>>((item) => {
//             "SalesPersonCode": item['SalesPersonCode'].toString(), // Ensure it's a String
//             "Name": item['Name']
//           }).toList();
//           final prefs = await SharedPreferences.getInstance();
//           salesPersonCode = prefs.getString('salesPersonCode') ?? '';
//           var matchedSalesPerson = salesPersons.firstWhere(
//                 (item) => item['SalesPersonCode'] == salesPersonCode,
//             orElse: () => {},
//           );
//           if (matchedSalesPerson.isNotEmpty) {
//             salesPersonName = matchedSalesPerson['Name'];
//           } else {
//             salesPersonName = null;
//           }
//
//           setState(() {
//             salesPersonItems = salesPersons;
//           });
//         }
//       }
//     } catch (error) {
//       print('Error: $error');
//     }
//   }
//   List<Map<String, dynamic>> Bpdata = [];
//   List<Map<String, dynamic>> filteredBpdata = [];
//
//   Future<void> selectBPData() async {
//     setState(() {
//       isLoading = true;
//     });
//     try {
//       final response = await BusinessPartnerAllService.selectBusinessPartner();
//       if (response.statusCode == 200) {
//         var responseBody = jsonDecode(response.body);
//         setState(() {
//           Bpdata = responseBody.cast<Map<String, dynamic>>();
//           filteredBpdata = Bpdata;
//         });
//         await selectData();
//
//         print('---------filterBP------${filteredBpdata}');
//       } else {
//         print('Failed to retrieve myactivity reports: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Exception occurred while retrieving myactivity reports: $error');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//   bool hasData = false;
//   String remark = '';
//   String remarkError = '';
//   TextEditingController remarkController = TextEditingController();
//
//   String? selectedLeadId;
//
//   void _showAssignModal(BuildContext context, leadId) {
//     String remark = ""; // Initialize variable
//     String? errorMessage; // Nullable to prevent null errors
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return StatefulBuilder( // Use StatefulBuilder to allow setState inside the dialog
//           builder: (context, setState) {
//             return Dialog(
//               backgroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Close Icon
//                       Align(
//                         alignment: Alignment.topRight,
//                         child: GestureDetector(
//                           onTap: () => Navigator.of(context).pop(),
//                           child: Icon(Icons.close, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       // Title
//                       Text(
//                         'Close Unassigned Lead',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xffB40028),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       // Remarks Label
//                       Align(
//                         alignment: Alignment.topLeft,
//                         child: Text(
//                           'Remarks',
//                           style: TextStyle(
//                             fontSize: 15,
//                             color: Colors.black,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 5),
//                       // Remarks TextField
//                       Theme(
//                         data: ThemeData(
//                           textSelectionTheme: TextSelectionThemeData(
//                             cursorColor: Color(0xffB40028),
//                           ),
//                         ),
//                         child: SizedBox(
//                           height: 53.0,
//                           child: Column(
//                             children: [
//                               TextField(
//                                 controller: remarkController,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     remark = value;
//                                     errorMessage = null; // Clear error on input
//                                   });
//                                 },
//                                 decoration: InputDecoration(
//                                   contentPadding: EdgeInsets.symmetric(horizontal: 10),
//                                   border: OutlineInputBorder(
//                                     borderSide: BorderSide.none,
//                                     borderRadius: BorderRadius.circular(10.0),
//                                   ),
//                                   fillColor: Color(0xffE1E2E3),
//                                   filled: true,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       if (errorMessage != null)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 0, left: 0,right: 100),
//                           child: Text(
//                             errorMessage!,
//                             style: TextStyle(color: Colors.red, fontSize: 14),
//                           ),
//                         ),
//                       const SizedBox(height: 20),
//                       // Save Button
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xffB40028),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           onPressed: () {
//                             if (remark.isEmpty) {
//                               setState(() {
//                                 errorMessage = "Please Enter Remark"; // Show error message
//                               });
//                             } else {
//                               handleAdd(leadId, remark, bline!, region!, salesPersonCode!, salesPersonName!);
//                               Navigator.pop(context); // Close dialog after saving
//                             }
//                           },
//                           child: Text(
//                             'Save',
//                             style: TextStyle(color: Colors.white, fontSize: 16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> handleAdd(selectedLeadId, remark, bline, salesPersonCode,regionCode,salesPersonName) async {
//     try {
//       Map<String, dynamic> data = {
//         "remark": remark,
//       };
//       final response = await UnassignLeadService.updateRemark(selectedLeadId, remark, bline, salesPersonCode,regionCode,salesPersonName, data);
//       if (response.statusCode == 200) {
//         if (mounted) {
//           showCustomDialog();
//         }
//       } else {
//         print('Failed to add lead: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Error: $error');
//     }
//   }
//   void showAlert(String message) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text("Error"),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop(); // Close the dialog
//               },
//               child: Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//   void LeadAlert() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           title: Text('Error'),
//           content: Text(
//             'Lead not found',
//             style: TextStyle(
//               color: Colors.black ,
//               fontSize: 15,// Customize Ok button text color
//             ),
//           ),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: Text(
//                 'Ok',
//                 style: TextStyle(
//                   color: Colors.black ,
//                   fontSize: 15,// Customize Ok button text color
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void showCustomDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           title: Text('Success!'),
//           content: Text(
//             'Remark Save Successfully!',
//             style: TextStyle(
//               color: Colors.black ,
//               fontSize: 15,// Customize Ok button text color
//             ),
//           ),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {
//                 Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(builder: (context) =>  UnassignedLead()),
//                       (Route<dynamic> route) => false,
//                 ); // Navigate back to RaiseTicket and remove previous routes
//               },
//               child: Text(
//                 'Ok',
//                 style: TextStyle(
//                   color: Colors.black ,
//                   fontSize: 15,// Customize Ok button text color
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//   void handlePhoneCall(String phoneNumber) async {
//     final Uri phoneUri = Uri(
//       scheme: 'tel',
//       path: phoneNumber,
//     );
//     if (await canLaunchUrl(phoneUri)) {
//       await launchUrl(phoneUri);
//     } else {
//       throw 'Could not launch $phoneUri';
//     }
//   }
//   void showAssignDialog(BuildContext context, Map<String, dynamic> item, List<Map<String, dynamic>> filteredBpdata) {
//     // print('----filterBP------${filteredBpdata}');
//     var mobile = item['SENDER_MOBILE'] ?? 'null';
//     var cardName = item['SENDER_COMPANY'] ?? 'null';
//     var requirements = item['SUBJECT'] ?? '';
//     var phone = (item['SENDER_PHONE'] == null || item['SENDER_PHONE'].toString().trim().isEmpty)
//         ? 'null'
//         : item['SENDER_PHONE'].toString();
//
//     var id = item['UNIQUE_QUERY_ID'] ?? '';
//
//     if (mobile.length > 10) {
//       mobile = mobile.substring(mobile.length - 10);
//     }
//     for (var bp in filteredBpdata) {
//       print('----filterBP------${filteredBpdata}');
//
//       var bpMobile = bp['Cellular'];
//       var bpCardName = bp['CardName'];
//       var bpcode = bp['CardCode'];
//       var bpcardName = bp['CardName'];
//       var bpcardPhone = bp['Phone1'];
//       var bpbline = bp['Bline'];
//       var bpsalesPersonCode = bp['SlpCode'];
//
//
//       if (cardName == bpCardName || mobile == bpMobile|| phone==bpcardPhone ) {
//         // print('--------------mobile---------${mobile}');
//         // print('--------------bpMobile---------${bpMobile}');
//         // print('--------------cardName---------${cardName}');
//         // print('--------------bpCardName---------${bpCardName}');
//         // print('--------------phone---------${phone}');
//         // print('--------------bpcardPhone---------${bpcardPhone}');
//         // print('--------------bpsalesPersonCode---------${bpsalesPersonCode}');
//         // print('--------------bpbline---------${bpbline}');
//
//         showDialog(
//           context: context,
//           barrierDismissible: true, // Allow dismissing the dialog by tapping outside
//           builder: (context) => AlertDialog(
//             title: Text("Success"),
//             content: Text("Lead exists, navigating to Lead Enquiry..."),
//             actions: <Widget>[
//               TextButton(
//                 child: Text('Cancel'),
//                 onPressed: () {
//                   Navigator.of(context).pop(); // Close the dialog
//                 },
//               ),
//               TextButton(
//                 child: Text('OK'),
//                 onPressed: () {
//                   Navigator.pushAndRemoveUntil(
//                     context,
//                     MaterialPageRoute(builder: (context) => EnquiryLead(cardName:bpcardName,id:id,code:bpcode,requirements:requirements,
//                         salesPerson:
//                         bpsalesPersonCode.toString(),bline:bpbline // ensure string
//                     )),
//                         (route) => false,
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//         return; // Exit loop early if a match is found
//       }
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: true, // Allow dismissing the dialog
//       builder: (context) => AlertDialog(
//         title: Text("Error"),
//         content: Text("Lead is not there,navigating to Add lead (BP)..."),
//         actions: <Widget>[
//           TextButton(
//             child: Text('Cancel'),
//             onPressed: () {
//               Navigator.of(context).pop(); // Close the dialog
//             },
//           ),
//           TextButton(
//             child: Text('OK'),
//             onPressed: () {
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) =>  UnassignedAddLead(item: item)),
//                     (Route<dynamic> route) => false,
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardScreen()),
//               (route) => false,
//         );
//         return false; // Prevent the default back button action
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: const Color(0xffB40028),
//           title: const Text(
//             'Indian Market Leads',
//             style: TextStyle(
//               fontSize: 22,
//               color: Colors.white,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             color: Colors.white,
//             onPressed: () {
//               Navigator.of(context).pop();
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => DashboardScreen()),
//                     (Route<dynamic> route) => false,
//               );
//             },
//           ),
//         ),
//         backgroundColor: const Color(0xffF0F1F5),
//         body:
//         Column(
//           children: [
//             SizedBox(height: 10,),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
//               child: SizedBox(
//                 child:
//                 TextField(
//                   controller: _searchController,
//                   onChanged: (value) {
//                     filterSearchResults(value);
//                   },
//                   cursorColor: Color(0xffB40028),
//                   decoration: InputDecoration(
//                     contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
//                     border: OutlineInputBorder(
//                       borderSide: BorderSide(width: 1.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderSide: BorderSide(width: 2.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderSide: BorderSide(width: 2.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     filled: true,
//                     fillColor: Colors.white,
//                     hintText: 'Search Name',
//                     hintStyle: TextStyle(
//                       color: Color(0xFF686E72),
//                       fontSize: 14,
//                       fontWeight: FontWeight.normal,
//                       fontFamily: 'Poppins',
//                     ),
//                     suffixIcon: _searchController.text.isNotEmpty
//                         ? IconButton(
//                       icon: Icon(Icons.cancel,color: Color(0xffB40028)),
//                       onPressed: clearSearch, // Clear the text field when clicked
//                     )
//                         : Icon(Icons.search,color: Color(0xffB40028)),
//                   ),
//                 ),
//
//               ),
//             ),
//             SizedBox(height: 15,),
//             filteredunassigned.isEmpty && !isLoading
//                 ? Center(
//               child: Padding(
//                 padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
//                 child: Text(
//                   'No Data',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontSize: 20,
//                     color: Colors.black,
//                   ),
//                 ),
//               ),
//             )
//                 : isLoading
//                 ? Padding(
//               padding: EdgeInsets.only(top: 50),
//               child: Center(
//                 child: CircularProgressIndicator(
//                   color: Color(0xffB40028),
//                 ),
//               ),
//             )
//                 : Expanded(
//               child: ListView.builder(
//                 itemCount: filteredunassigned.length,  // Ensure `value` exists
//                 itemBuilder: (context, index) {
//                   var item = filteredunassigned[index];
//                   print('-------------filteredunassigned-------------${filteredunassigned}');
//                   var cardName = (item['SENDER_COMPANY'] != null && item['SENDER_COMPANY'].toString().trim().isNotEmpty)
//                       ? item['SENDER_COMPANY']
//                       : 'null';
//                   var name = (item['SENDER_NAME'] != null && item['SENDER_NAME'].toString().trim().isNotEmpty)
//                       ? item['SENDER_NAME']
//                       : 'null';
//                   var id = (item['UNIQUE_QUERY_ID'] != null && item['UNIQUE_QUERY_ID'].toString().trim().isNotEmpty)
//                       ? item['UNIQUE_QUERY_ID']
//                       : 'null';
//                   var City = (item['SENDER_CITY'] != null && item['SENDER_CITY'].toString().trim().isNotEmpty)
//                       ? item['SENDER_CITY']
//                       : 'null';
//                   var mobile = (item['SENDER_MOBILE'] != null && item['SENDER_MOBILE'].toString().trim().isNotEmpty)
//                       ? item['SENDER_MOBILE']
//                       : 'null';
//                   var State = (item['SENDER_STATE'] != null && item['SENDER_STATE'].toString().trim().isNotEmpty)
//                       ? item['SENDER_STATE']
//                       : 'null';
//                   var Date = (item['QUERY_TIME'] != null && item['QUERY_TIME'].toString().trim().isNotEmpty)
//                       ? item['QUERY_TIME']
//                       : 'null';
//                   return  Padding(
//                     padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
//                     child:
//                     Card(
//                       color: Colors.white,
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding:
//                             const EdgeInsets.symmetric(horizontal: 16.0),
//                             child: Row(
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     cardName,
//                                     style: TextStyle(
//                                       color: Color(0xffB40028),
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 IconButton(
//                                   icon: Icon(Icons.add_ic_call,
//                                       color: Colors
//                                           .green), // Green color for the call icon
//                                   onPressed: () {
//                                     handlePhoneCall(
//                                         mobile); // Call the function with the mobile number
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Divider(
//                             color: Color(0xffE7E9EE),
//                             thickness: 2,
//                             height: 0,
//                           ),
//                           SizedBox(height: 10),
//                           Padding(
//                             padding:
//                             const EdgeInsets.symmetric(horizontal: 16.0),
//                             child: Row(
//                               children: [
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         id,
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "Id",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                       SizedBox(height: 10),
//                                       Text(
//                                         City,
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "City",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                       SizedBox(height: 10),
//                                       Text(
//                                         DateFormat('yyyy-MM-dd').format(DateTime.parse(Date)),
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "Date",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         name,
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "Name",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                       SizedBox(height: 10),
//                                       Text(
//                                         State,
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "State",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                       SizedBox(height: 10),
//                                       Text(
//                                         "",
//                                         style: TextStyle(
//                                             color: Colors.black,
//                                             fontSize: 16),
//                                       ),
//                                       Text(
//                                         "",
//                                         style: TextStyle(
//                                             color: Colors.grey, fontSize: 16),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//                                 // Expanded(
//                                 //   child: Column(
//                                 //     crossAxisAlignment:
//                                 //     CrossAxisAlignment.start,
//                                 //     children: [
//                                 //       Text(
//                                 //         DateFormat('yyyy-MM-dd').format(DateTime.parse(Date)),
//                                 //         style: TextStyle(
//                                 //             color: Colors.black,
//                                 //             fontSize: 16),
//                                 //       ),
//                                 //       Text(
//                                 //         "Date",
//                                 //         style: TextStyle(
//                                 //             color: Colors.grey, fontSize: 16),
//                                 //       ),
//                                 //       SizedBox(height: 10),
//                                 //       Text(
//                                 //         " ",
//                                 //         style: TextStyle(
//                                 //             color: Colors.black,
//                                 //             fontSize: 16),
//                                 //       ),
//                                 //       Text(
//                                 //         " ",
//                                 //         style: TextStyle(
//                                 //             color: Colors.grey, fontSize: 16),
//                                 //       ),
//                                 //     ],
//                                 //   ),
//                                 // ),
//                               ],
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Divider(
//                             color: Color(0xffE7E9EE),
//                             thickness: 2,
//                             height: 0,
//                           ),
//                           Align(
//                             alignment: Alignment.center,
//                             child: Padding(
//                               padding: const EdgeInsets.only(left: 0),
//                               child: Column(
//                                 children: [
//                                   Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       IconButton(
//                                         icon: FaIcon(
//                                           FontAwesomeIcons.timesCircle,
//                                           color: Color(0xffB40028),
//                                           size: 25,
//                                         ),
//                                         onPressed: () {
//                                           _showAssignModal(context,id);
//                                         },
//                                       ),
//                                       GestureDetector(
//                                         onTap: () {
//                                           print('-----showAssignDialog---${filteredBpdata.length}');
//                                           showAssignDialog(context, item, filteredBpdata);
//                                         },
//                                         child: Text(
//                                           "Assign To Leads Enquiry",
//                                           style: TextStyle(
//                                             color: Color(0xffB40028),
//                                             fontSize: 15,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//
//
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                   );
//                 },
//               ),
//             ),
//           ],
//
//         ),
//       ),
//     );
//   }
// }
//
//
//
//



import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:leister_app/DBServices/UnassignedLeadService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/UnAssigned_Lead/EnquiryLead.dart';
import 'package:leister_app/UnAssigned_Lead/UnAssignedAddLead.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:convert';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:intl/intl.dart';

class UnassignedLead extends StatefulWidget {
  @override
  _UnassignedLeadState createState() => _UnassignedLeadState();
}

class _UnassignedLeadState extends State<UnassignedLead> {
  //Api Call
  String _responseMessage = '';
  // String? sessionId;
  bool isLoading = true;
  List<Map<String, dynamic>> unassignedData = [];
  List<Map<String, dynamic>> filteredunassigned = [];
  TextEditingController _searchController = TextEditingController();
  Future<void> selectData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await UnassignLeadService.selectUnassignedLeads();
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        List<Map<String, dynamic>> tempData = responseBody.cast<Map<String, dynamic>>();

        // ✅ Sort descending by 'QUERY_TIME'
        tempData.sort((a, b) {
          DateTime dateA = DateTime.parse(a['QUERY_TIME']);
          DateTime dateB = DateTime.parse(b['QUERY_TIME']);
          return dateB.compareTo(dateA); // descending
        });

        setState(() {
          unassignedData = tempData;
          filteredunassigned = tempData;
        });

        // ✅ Optional: print sorted data
        for (var item in unassignedData) {
          print(item['QUERY_TIME']);
        }
      } else {
        print("Failed to fetch data: ${response.statusCode}");
      }
    } catch (error) {
      print('Exception occurred while retrieving activity reports: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredunassigned = unassignedData;
      });
      return;
    }
    setState(() {
      filteredunassigned = unassignedData.where((activity) {
        final itemName = activity['SENDER_COMPANY']?.toString().toLowerCase() ?? '';
        final itemCode = activity['UNIQUE_QUERY_ID']?.toString().toLowerCase() ?? '';
        return itemName.contains(query.toLowerCase()) ||
            itemCode.contains(query.toLowerCase());
      }).toList();
    });
    // String normalize(String value) =>
    //     value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
    //
    // filteredunassigned = unassignedData.where((report) {
    //   final searchQuery = normalize(query);
    //
    //   final Name = normalize(report['SENDER_COMPANY']?.toString() ?? '');
    //
    //   return Name.contains(searchQuery);
    // }).toList();
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
  }
  //String? sessionId;
  String responseMessage = "";
  String? salesPersonCode;
  String? regionCode;
  String? bline;
  String? region;
  List<String> blinedata = [];
  String? salesPersonName; // Stores the corresponding SalesPerson Name

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    regionCode = prefs.getString('regionCode') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    salesPersonName = prefs.getString('name') ?? '';

    region = prefs.getString('region') ?? '';
    print('*****RSS****${regionCode}${salesPersonCode}${salesPersonName}');
    // fetchSalesName();
    selectBPData();

  }
  // List<Map<String, dynamic>> salesPersonItems = []; // Stores SalesPerson list

  // Future<void> fetchSalesName() async {
  //   try {
  //     final response = await DropdownService.selectSalesperson();
  //     if (response.statusCode == 200) {
  //       var data = jsonDecode(response.body);
  //       if (data.containsKey('value') && data['value'] is List) {
  //         List<Map<String, dynamic>> salesPersons = data['value']
  //             .where((item) => item['SalesPersonCode'] != null) // Remove null codes
  //             .map<Map<String, dynamic>>((item) => {
  //           "SalesPersonCode": item['SalesPersonCode'].toString(), // Ensure it's a String
  //           "Name": item['Name']
  //         }).toList();
  //         final prefs = await SharedPreferences.getInstance();
  //         salesPersonCode = prefs.getString('salesPersonCode') ?? '';
  //         var matchedSalesPerson = salesPersons.firstWhere(
  //               (item) => item['SalesPersonCode'] == salesPersonCode,
  //           orElse: () => {},
  //         );
  //         if (matchedSalesPerson.isNotEmpty) {
  //           salesPersonName = matchedSalesPerson['Name'];
  //         } else {
  //           salesPersonName = null;
  //         }
  //
  //         setState(() {
  //           salesPersonItems = salesPersons;
  //         });
  //       }
  //     }
  //   } catch (error) {
  //     print('Error: $error');
  //   }
  // }
  List<Map<String, dynamic>> Bpdata = [];
  List<Map<String, dynamic>> filteredBpdata = [];

  Future<void> selectBPData() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await BusinessPartnerAllService.selectBusinessPartner();
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        setState(() {
          Bpdata = responseBody.cast<Map<String, dynamic>>();
          filteredBpdata = Bpdata;
        });
        await selectData();

        print('---------filterBP------${filteredBpdata}');
      } else {
        print('Failed to retrieve myactivity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving myactivity reports: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  bool hasData = false;
  String remark = '';
  String remarkError = '';
  TextEditingController remarkController = TextEditingController();

  String? selectedLeadId;

  void _showAssignModal(BuildContext context, leadId) {
    print('-----id----------${leadId}');
    String remark = ""; // Initialize variable
    String? errorMessage; // Nullable to prevent null errors
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Use StatefulBuilder to allow setState inside the dialog
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Close Icon
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            remarkController.clear(); // ✅ call clear() as a function
// close the dialog
                          },

                          child: Icon(Icons.close, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Title
                      Text(
                        'Close IndiaMart Leads',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffB40028),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Remarks Label
                      Align(
                        alignment: Alignment.topLeft,
                        child:Text.rich(
                          TextSpan(
                            text:
                          'Remarks',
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
                      const SizedBox(height: 5),
                      // Remarks TextField
                      Theme(
                        data: ThemeData(
                          textSelectionTheme: TextSelectionThemeData(
                            cursorColor: Color(0xffB40028),
                          ),
                        ),
                        child: SizedBox(
                          height: 53.0,
                          child: Column(
                            children: [
                              TextField(
                                controller: remarkController,
                                onChanged: (value) {
                                  setState(() {
                                    remark = value;
                                    errorMessage = null; // Clear error on input
                                  });
                                },
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  fillColor: Color(0xffE1E2E3),
                                  filled: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 0, left: 0,right: 100),
                          child: Text(
                            errorMessage!,
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffB40028),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (remark.isEmpty) {
                              setState(() {
                                errorMessage = "Please Enter Remark"; // Show error message
                              });
                            } else {
                              print('-----remark----------${remark}');
                              print('-----bline----------${bline!}');
                              print('-----region----------${region!}');
                              print('-----salesPersonCode----------${salesPersonCode!}');
                              print('-----salesPersonName----------${ salesPersonName!}');
                              print('-----id----------${leadId}');

                              handleAdd(leadId, remark,salesPersonCode!, salesPersonName!);
                              Navigator.pop(context); // Close dialog after saving
                            }
                          },
                          child: Text(
                            'Save',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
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

  Future<void> handleAdd(selectedLeadId, remark,  salesPersonCode,salesPersonName) async {
    try {
      Map<String, dynamic> data = {
        "remark": remark,
      };
      final response = await UnassignLeadService.updateRemark(selectedLeadId, remark ,salesPersonCode,salesPersonName, data);
      if (response.statusCode == 200) {
        if (mounted) {
          showCustomDialog();
        }
      } else {
        print('Failed to add lead: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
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
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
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

  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success!'),
          content: Text(
            // 'Remark updated successfully!',
            'Lead closed successfully!',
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
                    builder: (context) => UnassignedLead(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                ); // Navigate back to RaiseTicket and remove previous routes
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
  void handlePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }
  void showAssignDialog(BuildContext context, Map<String, dynamic> item, List<Map<String, dynamic>> filteredBpdata) {
    print('----filterBP------${filteredBpdata.length}');
    var mobile = item['SENDER_MOBILE'] ?? '';
    var cardName = item['SENDER_COMPANY'] ?? '';
    var requirements = item['SUBJECT'] ?? '';
    var phone = (item['SENDER_PHONE'] == null || item['SENDER_PHONE'].toString().trim().isEmpty)
        ? 'null'
        : item['SENDER_PHONE'].toString();

    var id = item['UNIQUE_QUERY_ID'] ?? '';

    if (mobile.length > 10) {
      mobile = mobile.substring(mobile.length - 10);
    }
    for (var bp in filteredBpdata) {
      var bpMobile = bp['Cellular'];
      var bpCardName = bp['CardName'];
      var bpcode = bp['CardCode'];
      var bpcardName = bp['CardName'];
      var bpcardPhone = bp['Phone1'];
      var bpsalesPersonCode = bp['SlpCode'];
      var regionName = bp['GroupName'];
    var bpbline = bp['Bline'];
      if (cardName == bpCardName || mobile == bpMobile|| phone==bpcardPhone ) {
        print('--------------mobile---------${mobile}');
        print('--------------bpMobile---------${bpMobile}');
        print('--------------cardName---------${cardName}');
        print('--------------bpCardName---------${bpCardName}');
        print('--------------phone---------${phone}');
        print('--------------bpcardPhone---------${bpcardPhone}');

        showDialog(
          context: context,
          barrierDismissible: true, // Allow dismissing the dialog by tapping outside
          builder: (context) => AlertDialog(
            title: Text("Success"),
            content: Text("Lead exists, navigating to Lead Enquiry..."),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
              ),
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>EnquiryLead(cardName:bpcardName,id:id,code:bpcode,requirements:requirements,
                          salesPerson:bpsalesPersonCode.toString(),
                          bline:bpbline,
                          regionName:regionName
                      )
                    ),
                  );
                },
              ),
            ],
          ),
        );
        return; // Exit loop early if a match is found
      }
    }

    showDialog(
      context: context,
      barrierDismissible: true, // Allow dismissing the dialog
      builder: (context) => AlertDialog(
        title: Text("Error"),
        content: Text("Lead is not there,navigating to Add lead (BP)..."),
        actions: <Widget>[
          TextButton(
            child: Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
          ),
          TextButton(
            child: Text('OK'),
            onPressed: () {

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => UnassignedAddLead(item: item)
                ),
              );
            },
          ),
        ],
      ),
    );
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
            'IndiaMart Leads',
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
        body:
        Column(
          children: [
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: SizedBox(
                child:
                TextField(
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
                    hintText: 'Search Name',
                    hintStyle: TextStyle(
                      color: Color(0xFF686E72),
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      fontFamily: 'Poppins',
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.cancel,color: Color(0xffB40028)),
                      onPressed: clearSearch, // Clear the text field when clicked
                    )
                        : Icon(Icons.search,color: Color(0xffB40028)),
                  ),
                ),

              ),
            ),
            SizedBox(height: 15,),
            filteredunassigned.isEmpty && !isLoading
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
                itemCount: filteredunassigned.length,
                // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = filteredunassigned[index];
                  // print('*unAss****${filteredunassigned}');
                  var cardName = (item['SENDER_COMPANY'] != null && item['SENDER_COMPANY'].toString().trim().isNotEmpty)
                      ? item['SENDER_COMPANY']
                      : 'null';
                  var name = (item['SENDER_NAME'] != null && item['SENDER_NAME'].toString().trim().isNotEmpty)
                      ? item['SENDER_NAME']
                      : 'null';
                  var id = (item['UNIQUE_QUERY_ID'] != null && item['UNIQUE_QUERY_ID'].toString().trim().isNotEmpty)
                      ? item['UNIQUE_QUERY_ID']
                      : 'null';
                  var City = (item['SENDER_CITY'] != null && item['SENDER_CITY'].toString().trim().isNotEmpty)
                      ? item['SENDER_CITY']
                      : 'null';
                  var mobile = (item['SENDER_MOBILE'] != null && item['SENDER_MOBILE'].toString().trim().isNotEmpty)
                      ? item['SENDER_MOBILE']
                      : 'null';
                  var State = (item['SENDER_STATE'] != null && item['SENDER_STATE'].toString().trim().isNotEmpty)
                      ? item['SENDER_STATE']
                      : 'null';
                  var Date = (item['QUERY_TIME'] != null && item['QUERY_TIME'].toString().trim().isNotEmpty)
                      ? item['QUERY_TIME']
                      : 'null';
                  return  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child:
                    Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cardName,
                                    style: TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add_ic_call,
                                      color: Colors
                                          .green), // Green color for the call icon
                                  onPressed: () {
                                    handlePhoneCall(
                                        mobile); // Call the function with the mobile number
                                  },
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            color: Color(0xffE7E9EE),
                            thickness: 2,
                            height: 0,
                          ),
                          SizedBox(height: 10),
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        id,
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "Id",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        City,
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "City",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        DateFormat('yyyy-MM-dd').format(DateTime.parse(Date)),
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "Date",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "Name",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        State,
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "State",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                       mobile,
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        "Mobile",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),

                                // Expanded(
                                //   child: Column(
                                //     crossAxisAlignment:
                                //     CrossAxisAlignment.start,
                                //     children: [
                                //       Text(
                                //         DateFormat('yyyy-MM-dd').format(DateTime.parse(Date)),
                                //         style: TextStyle(
                                //             color: Colors.black,
                                //             fontSize: 16),
                                //       ),
                                //       Text(
                                //         "Date",
                                //         style: TextStyle(
                                //             color: Colors.grey, fontSize: 16),
                                //       ),
                                //       SizedBox(height: 10),
                                //       Text(
                                //         " ",
                                //         style: TextStyle(
                                //             color: Colors.black,
                                //             fontSize: 16),
                                //       ),
                                //       Text(
                                //         " ",
                                //         style: TextStyle(
                                //             color: Colors.grey, fontSize: 16),
                                //       ),
                                //     ],
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          Divider(
                            color: Color(0xffE7E9EE),
                            thickness: 2,
                            height: 0,
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 0),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: FaIcon(
                                          FontAwesomeIcons.timesCircle,
                                          color: Color(0xffB40028),
                                          size: 25,
                                        ),
                                        onPressed: () {
                                          _showAssignModal(context,id);
                                          print('-----id----------${id}');
                                        },
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          print('-----showAssignDialog---${filteredBpdata.length}');
                                          showAssignDialog(context, item, filteredBpdata);
                                        },
                                        child: Text(
                                          "Assign To Leads Enquiry",
                                          style: TextStyle(
                                            color: Color(0xffB40028),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),


                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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





