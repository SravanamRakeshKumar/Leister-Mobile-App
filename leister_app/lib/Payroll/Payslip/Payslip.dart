import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/PayslipService.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

// REMOVED: import 'package:flutter_downloader/flutter_downloader.dart';

class Payslip extends StatefulWidget {
  final Map<String, dynamic>? data;
  
  // REMOVED: main() method from here - it should be in main.dart
  
  Payslip({this.data});
  
  @override
  State<Payslip> createState() => _PayslipState();
}

class _PayslipState extends State<Payslip> {
  String? username = '';
  String? cardCode;
  String? branch;
  String? empcode;
  String? empId;
  String? firstName;
  String? sessionId;
  String _responseMessage = '';
  TextEditingController userIdController = TextEditingController();
  TextEditingController userNameDaysController = TextEditingController();
  
  // REMOVED: _flutterMediaDownloaderPlugin declaration
  
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? 'null';
    username = prefs.getString('name') ?? 'Username';
    branch = prefs.getString('branch') ?? 'null';
    empcode = prefs.getString('empCode') ?? 'null';
    empId = prefs.getString('empId') ?? 'null';
    sessionId = prefs.getString('sessionId');
    firstName = prefs.getString('firstName');
    
    userNameDaysController.text = username ?? '';
    userIdController.text = empId ?? '';
  }
  
  @override
  void initState() {
    super.initState();
    loadUserData();
    selectedMonth = months[DateTime.now().month - 1];
    selectedYear = DateTime.now().year.toString();
  }
  
  String? selectedMonth;
  final List<String> months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];
  
  String? selectedYear;
  final List<String> years = List.generate(
    DateTime.now().year - 1899,
    (index) => (1900 + index).toString(),
  );
  
  String? payslipFilePath;
  bool showTextField = false;
  
  Future<void> handleAdd() async {
    try {
      final data = {
        "empId": empId,
        "empName": firstName,
        "monthName": selectedMonth,
        "monthYear": selectedYear
      };
      
      final response = await PayslipService.addPayslip(data);
      
      if (response.statusCode == 200) {
        if (response.body.contains("Payslip not found")) {
          setState(() {
            _responseMessage = "Payslip not found";
            showTextField = false;
          });
          showAlert(_responseMessage);
        } else if (response.body.contains(".pdf")) {
          setState(() {
            payslipFilePath = response.body.trim();
            showTextField = true;
          });
          if (kDebugMode) {
            print('Payslip added successfully');
          }
        }
      } else {
        setState(() {
          _responseMessage = jsonDecode(response.body)['message'];
          showTextField = false;
        });
        showAlert(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: $error";
        showTextField = false;
      });
      showAlert(_responseMessage);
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
            'Download Successfully!',
            style: TextStyle(color: Colors.black, fontSize: 15),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PayrollListView(),
                  ),
                );
              },
              child: Text(
                'Ok',
                style: TextStyle(color: Colors.black, fontSize: 15),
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
                Navigator.pop(context);
              },
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
  
  // ADD THIS: Download method using url_launcher or alternative
  Future<void> downloadPayslip(String filePath) async {
    // Use url_launcher or implement download logic here
    // Example: await launchUrl(Uri.parse(filePath));
    print('Downloading: $filePath');
    // TODO: Implement actual download logic
  }
  
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PayrollListView()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Payslip',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => PayrollListView()),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Month', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                          SizedBox(height: 8),
                          Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Color(0xffB40028)),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                hint: Text('Month'),
                                value: selectedMonth,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedMonth = value ?? '';
                                  });
                                },
                                items: months.map((month) => 
                                  DropdownMenuItem(value: month, child: Text(month))
                                ).toList(),
                                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Year', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                          SizedBox(height: 8),
                          Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Color(0xffB40028)),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: selectedYear,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedYear = value ?? '';
                                  });
                                },
                                items: years.map((year) => 
                                  DropdownMenuItem(value: year, child: Text(year))
                                ).toList(),
                                icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Color(0xffB40028),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.search, size: 20, color: Colors.white),
                        onPressed: handleAdd,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
        floatingActionButton: (showTextField == true && payslipFilePath != null)
            ? FloatingActionButton(
                onPressed: () {
                  downloadPayslip(payslipFilePath!);
                },
                child: Icon(Icons.file_download_outlined, color: Colors.white),
                backgroundColor: Color(0xffB40028),
              )
            : null,
      ),
    );
  }
}


































// import 'package:flutter/material.dart';
// import 'package:leister_app/DBServices/PayslipService.dart';
// import 'package:leister_app/Payroll/PayrollListView.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart';
// import 'dart:convert';
// import 'package:flutter_downloader/flutter_downloader.dart';
// class Payslip extends StatefulWidget {
//   final Map<String, dynamic>? data;
//   void main() async {
//     // final _flutterMediaDownloaderPlugin = MediaDownload();

//     runApp(Payslip());
//   }

//   Payslip({this.data});
//   @override
//   State<Payslip> createState() => _PayslipState();
// }

// class _PayslipState extends State<Payslip> {
//   String? username = '';
//   String? cardCode;
//   String? branch;
//   String? empcode;
//   String? empId;
//   String? firstName;

//   String? sessionId;
//   String _responseMessage = '';
//   TextEditingController userIdController = TextEditingController();
//   TextEditingController userNameDaysController = TextEditingController();

//   void loadUserData() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     cardCode = prefs.getString('CardCode') ?? 'null';
//     username =  prefs.getString('name') ?? 'Username';
//     branch = prefs.getString('branch') ?? 'null';
//     empcode = prefs.getString('empCode') ?? 'null';
//     empId = prefs.getString('empId') ?? 'null';
//     sessionId = prefs.getString('sessionId');
//     firstName = prefs.getString('firstName');

//     userNameDaysController.text = username ?? '';
//     userIdController.text = empId ?? '';
//   }
//   @override

//   void initState() {
//     super.initState();
//     loadUserData();
//     selectedMonth = months[DateTime.now().month - 1];
//     selectedYear = DateTime.now().year.toString();
//   }
//   String? selectedMonth;
//   final List<String> months = [
//     "January",
//     "February",
//     "March",
//     "April",
//     "May",
//     "June",
//     "July",
//     "August",
//     "September",
//     "October",
//     "November",
//     "December"
//   ];
//   String? selectedYear;
//   final List<String> years = List.generate(
//     DateTime.now().year - 1899,
//         (index) => (1900 + index).toString(),
//   );
//   String? payslipFilePath;
//   bool showTextField = false;

//   Future<void> handleAdd() async {
//     try {
//       final data = {
//         "empId": empId,
//         "empName": firstName,
//         "monthName": selectedMonth,
//         "monthYear": selectedYear
//       };
//       // print('-------data-----${data}');
//       final response = await PayslipService.addPayslip(data);
//       // print('Response Status Code: ${response.statusCode}');
//       // print('Response Body: ${response.body}');

//       if (response.statusCode == 200) {
//         if (response.body.contains("Payslip not found")) {
//           setState(() {
//             _responseMessage = "Payslip not found";
//             showTextField = false;
//           });
//           showAlert(_responseMessage);
//         } else if (response.body.contains(".pdf")) {
//           setState(() {
//             payslipFilePath = response.body.trim();
//             showTextField = true;
//           });
//           // print('-------datasenable----${showTextField}');
//           if (kDebugMode) {
//             print('Payslip added successfully');
//           }
//         }
//       } else {
//         setState(() {
//           _responseMessage = jsonDecode(response.body)['message'];
//           showTextField = false;
//         });
//         showAlert(_responseMessage);
//       }
//     } catch (error) {
//       setState(() {
//         _responseMessage = "Error: $error";
//         showTextField = false;
//       });
//       showAlert(_responseMessage);
//     }
//   }
//   // final _flutterMediaDownloaderPlugin = MediaDownload();
//   void showCustomDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           title: Text('Success!'),
//           content: Text(
//             'Download Successfully!',
//             style: TextStyle(
//               color: Colors.black ,
//               fontSize: 15,// Customize Ok button text color
//             ),
//           ),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {

//                 Navigator.of(context).push(
//                   MaterialPageRoute(
//                     builder: (context) => PayrollListView(
//                       // OutstandingId: cardCode,
//                       // customername: cardName,
//                     ),
//                   ),
//                 );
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
//                 Navigator.pop(context);
//               },
//               child: Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (context) => PayrollListView(
//               // OutstandingId: cardCode,
//               // customername: cardName,
//             ),
//           ),
//         );
//         return false; // Prevent the default back button action
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Color(0xffB40028),
//           title: Text(
//             'Payslip',
//             style: TextStyle(
//               fontSize: 22,
//               color: Colors.white,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () {

//               Navigator.of(context).push(
//                 MaterialPageRoute(
//                   builder: (context) => PayrollListView(
//                     // OutstandingId: cardCode,
//                     // customername: cardName,
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//         backgroundColor: Color(0xffF0F1F5),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Expenses Dropdown and Amount Input
// //                 Row(
// //                   crossAxisAlignment: CrossAxisAlignment.center, // Aligns items properly
// //                   children: [
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text('Month', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
// //                           SizedBox(height: 8),
// //                           Container(
// //                             height: 40,
// //                             decoration: BoxDecoration(
// //                               color: Colors.white,
// //                               borderRadius: BorderRadius.circular(10),
// //                               border: Border.all(color: Color(0xffB40028)),
// //                             ),
// //                             padding: EdgeInsets.symmetric(horizontal: 12),
// //                             child: DropdownButtonHideUnderline(
// //                               child: DropdownButton<String>(
// //                                 isExpanded: true,
// //                                 hint: Text('Expense'),
// //                                 value: selectedMonth,
// //                                 onChanged: (String? value) {
// //                                   setState(() {
// //                                     selectedMonth = value ?? '';
// //                                   });
// //                                 },
// //                                 items: months.map((expense) => DropdownMenuItem(value: expense, child: Text(expense))).toList(),
// //                                 icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     SizedBox(width: 10),
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text('Year', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
// //                           SizedBox(height: 8),
// //                           Container(
// //                             height: 40,
// //                             decoration: BoxDecoration(
// //                               color: Colors.white,
// //                               borderRadius: BorderRadius.circular(10),
// //                               border: Border.all(color: Color(0xffB40028)),
// //                             ),
// //                             padding: EdgeInsets.symmetric(horizontal: 12),
// //                             child: DropdownButtonHideUnderline(
// //                               child: DropdownButton<String>(
// //                                 isExpanded: true,
// //                                 // hint: Text('Expense'),
// //                                 value: selectedYear,
// //                                 onChanged: (String? value) {
// //                                   setState(() {
// //                                     selectedYear = value ?? '';
// //                                   });
// //                                 },
// //                                 items: years.map((expense) => DropdownMenuItem(value: expense, child: Text(expense))).toList(),
// //                                 icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Container(
// //                       width: 20,
// //                       height: 20,
// //                       color: Color(0xffB40028), // Background to contrast with white icon
// // // Set your desired width
// // //                       padding: const EdgeInsets.fromLTRB(0, 30, 0, 0),
// //                       // alignment: Alignment.center,
// //                       // decoration: BoxDecoration(
// //                       //   border: Border.all(color: Colors.grey), // Border around the container
// //                       //   borderRadius: BorderRadius.circular(8), // Rounded corners (optional)
// //                       // ),
// //                       child: IconButton(
// //                         icon: Icon(Icons.search, size: 20, color: Colors.white), // White icon
// //                         onPressed: handleAdd,
// //                       ),
// //                     ),
// //
// //                   ],
// //                 ),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.end, // Aligns bottom of all columns
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Month', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
//                           SizedBox(height: 8),
//                           Container(
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(color: Color(0xffB40028)),
//                             ),
//                             padding: EdgeInsets.symmetric(horizontal: 12),
//                             child: DropdownButtonHideUnderline(
//                               child: DropdownButton<String>(
//                                 isExpanded: true,
//                                 hint: Text('Expense'),
//                                 value: selectedMonth,
//                                 onChanged: (String? value) {
//                                   setState(() {
//                                     selectedMonth = value ?? '';
//                                   });
//                                 },
//                                 items: months.map((expense) => DropdownMenuItem(value: expense, child: Text(expense))).toList(),
//                                 icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(width: 10),
//                     Expanded(
//                       child:
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Year', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
//                           SizedBox(height: 8),
//                           Container(
//                             height: 40,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(color: Color(0xffB40028)),
//                             ),
//                             padding: EdgeInsets.symmetric(horizontal: 12),
//                             child: DropdownButtonHideUnderline(
//                               child: DropdownButton<String>(
//                                 isExpanded: true,
//                                 value: selectedYear,
//                                 onChanged: (String? value) {
//                                   setState(() {
//                                     selectedYear = value ?? '';
//                                   });
//                                 },
//                                 items: years.map((expense) => DropdownMenuItem(value: expense, child: Text(expense))).toList(),
//                                 icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028), size: 30),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(width: 10),
//                     Container(
//                       height: 40,
//                       width: 40,
//                       decoration: BoxDecoration(
//                         color: Color(0xffB40028),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: IconButton(
//                         padding: EdgeInsets.zero,
//                         icon: Icon(Icons.search, size: 20, color: Colors.white),
//                         // onPressed: () async {
//                         //   _flutterMediaDownloaderPlugin.downloadMedia(context,'D:/Payslip/2_Mahalakshmi_January_2025.pdf');
//                         // },
//                         onPressed: handleAdd,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 20),

//               ],
//             ),
//           ),
//         ),
//         // if (payslipFilePath != null ) ...[
//         //     floatingActionButton: FloatingActionButton(
//         //   onPressed: () {
//         //       print('-****payslipFilePath---${payslipFilePath}');
//         //       _flutterMediaDownloaderPlugin.downloadMedia(context, payslipFilePath!);
//         //
//         //   },
//         //   child: Icon(
//         //     Icons.file_download_outlined,
//         //     color: Colors.white,
//         //   ),
//         //   backgroundColor: Color(0xffB40028),
//         //
//         // ),
//         floatingActionButton: (showTextField == true)
//             ? FloatingActionButton(
//           onPressed: () {
//             print('-****payslipFilePath---${payslipFilePath}');
//             _flutterMediaDownloaderPlugin.downloadMedia(context, payslipFilePath!);
//           },
//           child: Icon(Icons.file_download_outlined, color: Colors.white),
//           backgroundColor: Color(0xffB40028),
//         )
//             : null,
//       ),
//     );
//   }
// }
