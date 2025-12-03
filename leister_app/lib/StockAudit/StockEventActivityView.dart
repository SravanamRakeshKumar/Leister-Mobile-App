// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';
// import 'package:leister_app/StockAudit/AddStockEventActivity.dart';
// import 'package:leister_app/StockAudit/StockEventDetails.dart';
//
//
// class StockEventActivityView extends StatefulWidget {
//
//
//   @override
//   _StockEventActivityViewState createState() => _StockEventActivityViewState();
// }
// class _StockEventActivityViewState extends State<StockEventActivityView> {
//
//
//
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => StockEventDetails(stockid: '', name: '', description: '',)),
//               (Route<dynamic> route) => false,
//         );
//         return false; // Prevent the default back button action
//       },
//       child: Scaffold(
//         appBar: AppBar(
//             backgroundColor: Color(0xffB40028),
//             title: Text(
//               'Stock Event Activity',
//               style: TextStyle(
//                 fontSize: 22,
//                 color: Colors.white,
//                 fontFamily: 'Poppins', // Set the text color of the app bar here
//               ),
//             ),
//             leading: IconButton(
//               icon: Icon(Icons.arrow_back),
//               color: Colors.white,
//               onPressed: () {
//                 Navigator.of(context).pop(); // Close the alert
//                 Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(builder: (context) =>StockEventDetails(stockid: '', name: '', description: '',)),
//                       (Route<dynamic> route) => false,
//                 ); // Navigate back to RaiseTicket and remove previous routes
//               },
//             ),
//           ),
//           backgroundColor: Color(0xffF0F1F5),
//           body:
//           ListView(
//             padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
//             children: [
//               SizedBox(height: 10),
//
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
//                 child: Container(
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.white,
//                       elevation: 4, // Adjust the elevation value (default is 2.0)
//                       padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         side: BorderSide(
//                           color: Color(0xffB40028), // Set the border color
//                           width: 2, // Set the border width
//                         ),
//                       ),
//                     ),
//                     onPressed: () {
//                       // Handle button press if needed
//                     },
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: <Widget>[
//                               Text(
//                                 'TEST 2024 (TEST 2024)',
//                                 textAlign: TextAlign.center,
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 15,
//                                   color: Color(0xffB40028),
//                                 ),
//                               ),
//                               SizedBox(height: 5), // Add spacing between the lines
//                               Text(
//                                 '7.1',
//                                 textAlign: TextAlign.center,
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 15,
//                                   color: Color(0xffB40028),
//                                 ),
//                               ),
//                               SizedBox(height: 5), // Add spacing between the lines
//                               Text(
//                                 'Clips 1',
//                                 textAlign: TextAlign.center,
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 15,
//                                   color: Color(0xffB40028),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
//                 child: Card(
//                   child: Container(
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,                    elevation: 0,
//                         padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                       ),
//                       onPressed: () {
//                         // Handle button press if needed
//                       },
//                       child:
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.only(left: 23.0, right: 16.0),
//                             child: Row(
//                               children: [
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Chennai",
//                                             style: TextStyle(
//                                               color: Colors.black,
//                                               fontSize: 15,
//
//                                             ),
//                                           ),
//                                           Text(
//                                             "Warehouse Name",
//                                             style: TextStyle(
//                                               color: Colors.grey,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       SizedBox(height: 10),
//                                       Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "1",
//                                             style: TextStyle(
//                                               color: Colors.black,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                           Text(
//                                             "Stock",
//                                             style: TextStyle(
//                                               color: Colors.grey,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//
//                                     ],
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "001",
//                                             style: TextStyle(
//                                               color: Colors.black,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                           Text(
//                                             "Rack Number",
//                                             style: TextStyle(
//                                               color: Colors.grey,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       SizedBox(height: 10),
//                                       Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Hari Ganesh K",
//                                             style: TextStyle(
//                                               color: Colors.black,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                           Text(
//                                             "User",
//                                             style: TextStyle(
//                                               color: Colors.grey,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//             ],
//           ),
//           floatingActionButton: MediaQuery.of(context).viewInsets.bottom == 0
//               ? FloatingActionButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => AddEventActivity(name: '', description: '', itemNo: '', itemDescription: '', stockid: '',),
//                 ),
//               );
//             },
//             child: Icon(
//               Icons.add,
//               color: Colors.white,
//               size: 29,
//             ),
//             backgroundColor: Color(0xffB40028),
//           )
//               : null,
//         ),
//       );
//   }
// }
