import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/LoginLoggedService.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/LoginService.dart';
import 'package:leister_app/DBServices/UserMappingService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/LoginChangePassword/LoginChangePassword.dart';
import 'package:leister_app/LoginSplash.dart';
import 'package:leister_app/Profile/Change_password.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'DBServices/ServiceLayerService/FCMTokenService.dart';

void main() {
  runApp(LoginApp());
}

class LoginApp extends StatefulWidget {
  @override
  _LoginAppState createState() => _LoginAppState();
}

class _LoginAppState extends State<LoginApp> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cardCodeController = TextEditingController();
  String usernameErrorMessage = '';
  String passwordErrorMessage = '';
  bool isAuthenticated = false;
  List<Map<String, dynamic>> filteredOutstanding = [];

  Future<String?> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    }
    return null;
  }

  String costCenter = '';

  @override
  void initState() {
    super.initState();
    costCenter = _usernameController.text;
    print('----costCenter---${costCenter}');
  }

  void sendTokenToBackend(String userId, String fcmToken,
      String salespersonCode, String deviceId, String source) {
    FCMTokenService.addToken(
        userId, fcmToken, salespersonCode, deviceId, source);
  }

  Map<String, dynamic> userMappingData = {};
  List<String> blinedata = [];
  List<String> groupNameData = [];

  Future<void> fetchUserMapping(String costCenter) async {
    try {
      final response = await UserMappingService.selectusermaping(costCenter);
      var responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('=======responseBody=====${responseBody}');

        setState(() {
          userMappingData = responseBody;
          blinedata = List<String>.from(responseBody['rules']['U_BLine']);
          groupNameData = List<String>.from(responseBody['rules']['GroupName']);
        });

        print('=======blinedata=====${blinedata}');
      } else {
        print('Failed to retrieve user mapping: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving user mapping: $error');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  String bline = "";
  String region = "";
  String regionCode = "";
  String salesPersonCode = "";
  String CardCode = "";
  String name = "";
  String mobile = "";
  String email = "";
  String employeeID = "";
  String salesCode = "";
  String role = "";
  String empId = "";
  String empCode = "";
  String branch = "";
  String dateofjoin = "";
  String firstName = "";
  String JobTitle = "";
  String password = "";
  String source = "MOBILE";

  String salesPersonCodefetchNotifications = "";
  String loggedIn = "loggedIn";

  Future<void> fetchUserFlutter(costCenter, loggedIn) async {
    try {
      final response =
          await LoginLoggedService.selectLogin(costCenter, loggedIn);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData == true) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DashboardScreen(),
            ),
          );
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LoginChangePassword(),
            ),
          );
        }
      } else {
        print('Failed to retrieve user login status: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while checking login status: $error');
    }
  }

  Future<void> handleLogin(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final response =
          await LoginService.addLoginPrefer(_usernameController.text);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData.containsKey('value') &&
            responseData['value'] is List) {
          final List<dynamic> values = responseData['value'];

          final user = values.firstWhere(
            (item) =>
                item['Code'].toString().trim() ==
                    _cardCodeController.text.trim() &&
                item['Password'].toString().trim() ==
                    _passwordController.text.trim() &&
                item['MobileAppStatus'].toString().trim().toUpperCase() == "Y",
            orElse: () => null,
          );

          final ralfhusername = _cardCodeController.text;
          await prefs.setString('ralfhusername', ralfhusername);
          print('---------ralfhusername------$ralfhusername');

          if (user != null) {
            if (user['MobileAppStatus'] != "Y") {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text("Inactive User"),
                    content: Text(
                      "Your account is inactive. Please contact admin.",
                    ),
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
              return;
            }

            bline = user['BusinessLine']?.toString() ?? '';
            CardCode = user['CostCenter']?.toString() ?? '';
            region = user['RegionName']?.toString() ?? 'null';
            salesPersonCode = user['SalesPersonCode']?.toString() ?? 'null';
            salesPersonCodefetchNotifications =
                user['SalesPersonCode']?.toString() ?? '';
            regionCode = user['RegionCode']?.toString() ?? '';
            name = user['Name']?.toString() ?? 'null';
            mobile = user['Mobile']?.toString() ?? 'null';
            role = user['Role']?.toString() ?? 'null';
            email = user['Email']?.toString() ?? '';
            employeeID = user['EmployeeID']?.toString() ?? 'null';
            empId = user['EMPID']?.toString() ?? 'null';
            branch = user['Branch']?.toString() ?? 'null';
            empCode = user['EMPCode']?.toString() ?? 'null';
            dateofjoin = user['DOJ']?.toString() ?? 'null';
            firstName = user['FirstName']?.toString() ?? 'null';
            JobTitle = user['JobTitle']?.toString() ?? 'null';
            password = user['Password']?.toString() ?? 'null';

            final username = _usernameController.text;

            await prefs.setString('empId', empId);
            await prefs.setString('salesPersonCodefetchNotifications',
                salesPersonCodefetchNotifications);
            await prefs.setString('bline', bline);
            await prefs.setString('region', region);
            await prefs.setString('salesPersonCode', salesPersonCode);
            await prefs.setString('password', password);
            await prefs.setString('CardCode', CardCode);
            await prefs.setString('regionCode', regionCode);
            await prefs.setString('name', name);
            await prefs.setString('mobile', mobile);
            await prefs.setString('email', email);
            await prefs.setString('role', role);
            await prefs.setString('employeeID', employeeID);
            await prefs.setString('branch', branch);
            await prefs.setString('empCode', empCode);
            await prefs.setString('dateofjoin', dateofjoin);
            await prefs.setString('firstName', firstName);
            await prefs.setString('username', username);
            await prefs.setString('JobTitle', JobTitle);

            print('---------handleLogin------$CardCode');
            print(
                '---------salesPersonCodesalesPersonCode------$salesPersonCode');
            print('Saved JobTitle during login: $JobTitle');

            await prefs.setBool('isAuthenticated', true);
            print('---------handleLogin------$user');

            await addRole(user);

            await prefs.setStringList('blinedata', blinedata);
            await prefs.setStringList('groupNameData', groupNameData);
            print('-------blinedata------$blinedata');
            print('-------blinedata------$groupNameData');

            String? token = await FirebaseMessaging.instance.getToken();
            String? deviceId = await getDeviceId();

            if (CardCode.isNotEmpty &&
                salesPersonCode.isNotEmpty &&
                token != null &&
                token.isNotEmpty &&
                deviceId != null) {
              sendTokenToBackend(
                  CardCode, token, salesPersonCode, deviceId, source);
            } else {
              print(
                  "⚠️ Missing required parameters: CardCode: $CardCode, SalesPersonCode: $salesPersonCode, Token: $token, DeviceID: $deviceId");
            }

            fetchUserFlutter(_usernameController.text, loggedIn);
          } else {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text("Login Failed"),
                  content: Text("Invalid credentials. Please try again."),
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
        }
      }
    } catch (error) {
      print("❌ Error during login: $error");
    }
  }

  Future<void> addRole(Map<String, dynamic> userData) async {
    if (userData.isEmpty) {
      print("User data not found!");
      print('*********${userData}');
      return;
    }

    final Map<String, dynamic> data = {
      "userId": userData["CostCenter"],
      "bline": userData["BusinessLine"],
      "groupcode": userData["RegionName"],
      "createdSalespersoncode": userData["SalesPersonCode"],
      "userRoleMapping": [
        {
          "assignrole": userData["Role"],
          "assignrolecode": userData["Role"],
          "userId": userData["CostCenter"],
          "usercode": userData["SalesPersonCode"],
          "status": userData["Active"] == "Y" ? 1 : 0,
          "bline": userData["BusinessLine"],
          "groupcode": userData["RegionName"],
          "createdSalespersoncode": userData["SalesPersonCode"],
          "createdAt": DateTime.now().toIso8601String(),
        }
      ],
      "userReportingTo": [
        {
          "userReporingname": userData["Name"],
          "userReportingcode": userData["CostCenter"],
          "userId": userData["CostCenter"],
          "usercode": userData["SalesPersonCode"],
          "userRole": userData["Role"],
          "regioncode": userData["RegionCode"],
          "status": userData["Active"] == "Y" ? 1 : 0,
          "bline": userData["BusinessLine"],
          "groupcode": userData["RegionName"],
          "createdSalespersoncode": userData["SalesPersonCode"],
          "createdAt": DateTime.now().toIso8601String(),
        }
      ]
    };

    print("----------------------data: $data");

    try {
      final response = await RoleService.Addrolemappingdefault(data);

      if (response.statusCode == 200) {
        print("Role added successfully: ${response.body}");
      } else {
        //print("Error adding role: ${response.statusCode} - ${response.body}");
      }
    } catch (error) {
      //print("Error adding role: $error");
    }
  }

  void handleSubmit() {
    setState(() {
      if (_cardCodeController.text.isEmpty) {
        usernameErrorMessage = 'Please Enter Username';
      } else {
        usernameErrorMessage = '';
      }
      if (_passwordController.text.isEmpty) {
        passwordErrorMessage = 'Please Enter Password';
      } else {
        passwordErrorMessage = '';
      }
    });

    if (usernameErrorMessage.isEmpty && passwordErrorMessage.isEmpty) {
      handleLogin(context);
    }
  }

  void _logout() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginApp()),
    );
  }

  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => LoginSplash(),
          ),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Background with gradient or color
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.white,
            ),

            // Top Logo Image - Reduced zoom
            Positioned(
              top: -40,
              left: 0,
              right: 0,
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height *
                    0.4, // Increased height for less zoom
                child: Image.asset(
                  'assets/Logo.jpg',
                  fit: BoxFit
                      .cover, // Changed from cover to contain to reduce zoom
                  alignment: Alignment.center,
                ),
              ),
            ),

            // White Card with visible rounded corners
            Positioned(
              top: MediaQuery.of(context).size.height *
                  0.30, // Start lower to show more of logo
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(35), // Increased radius
                    topRight: Radius.circular(35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      spreadRadius: 5,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60, bottom: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // LEISTER title image - smaller
                        Container(
                          width: 200,
                          height: 45,
                          margin: EdgeInsets.only(bottom: 40),
                          child: Image.asset(
                            'assets/title.png',
                            fit: BoxFit.contain,
                          ),
                        ),

                        // Form Container with proper spacing
                        Container(
                          width: MediaQuery.of(context).size.width * 0.85,
                          child: Column(
                            children: [
                              // Employee ID Field
                              Container(
                                margin: EdgeInsets.only(bottom: 30),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 55,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Color(0xFFD0D0D0),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          TextField(
                                            controller: _cardCodeController,
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 16,
                                              ),
                                              border: InputBorder.none,
                                              hintText: 'e.g. LI - 0001',
                                              hintStyle: TextStyle(
                                                color: Color(0xFF999999),
                                                fontSize: 15,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontFamily: 'Poppins',
                                              color: Colors.black87,
                                            ),
                                            cursorColor: Color(0xFFB40028),
                                            onChanged: (value) {
                                              setState(() {
                                                usernameErrorMessage = value
                                                        .isEmpty
                                                    ? 'Please Enter Username'
                                                    : '';
                                                if (value.isNotEmpty &&
                                                    _passwordController
                                                        .text.isEmpty) {
                                                  passwordErrorMessage =
                                                      'Please Enter Password';
                                                }
                                                if (value ==
                                                    'ralfh@gmail.com') {
                                                  _usernameController.text =
                                                      'LI-0286';
                                                } else {
                                                  _usernameController.text =
                                                      value;
                                                }
                                              });
                                              fetchUserMapping(
                                                  _usernameController.text);
                                            },
                                          ),
                                          Positioned(
                                            top: -12,
                                            left: 12,
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              color: Colors.white,
                                              child: Text(
                                                'Employee ID',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF666666),
                                                  fontFamily: 'Poppins',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (usernameErrorMessage.isNotEmpty)
                                      Padding(
                                        padding:
                                            EdgeInsets.only(top: 8, left: 5),
                                        child: Text(
                                          usernameErrorMessage,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.red,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Password Field
                              Container(
                                margin: EdgeInsets.only(bottom: 40),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 55,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Color(0xFFD0D0D0),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          TextField(
                                            controller: _passwordController,
                                            obscureText: !_isPasswordVisible,
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 16,
                                              ),
                                              border: InputBorder.none,
                                              hintText: 'Enter Your Password',
                                              hintStyle: TextStyle(
                                                color: Color(0xFF999999),
                                                fontSize: 15,
                                                fontFamily: 'Poppins',
                                              ),
                                              suffixIcon: Padding(
                                                padding:
                                                    EdgeInsets.only(right: 12),
                                                child: IconButton(
                                                  icon: Icon(
                                                    _isPasswordVisible
                                                        ? Icons.visibility
                                                        : Icons.visibility_off,
                                                    size: 22,
                                                    color: Color(0xFF666666),
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      _isPasswordVisible =
                                                          !_isPasswordVisible;
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontFamily: 'Poppins',
                                              color: Colors.black87,
                                            ),
                                            cursorColor: Color(0xFFB40028),
                                            onChanged: (value) {
                                              setState(() {
                                                passwordErrorMessage = value
                                                            .isEmpty &&
                                                        _usernameController
                                                            .text.isNotEmpty
                                                    ? 'Please Enter Password'
                                                    : '';
                                              });
                                            },
                                          ),
                                          Positioned(
                                            top: -12,
                                            left: 12,
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              color: Colors.white,
                                              child: Text(
                                                'Password',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF666666),
                                                  fontFamily: 'Poppins',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (passwordErrorMessage.isNotEmpty)
                                      Padding(
                                        padding:
                                            EdgeInsets.only(top: 8, left: 5),
                                        child: Text(
                                          passwordErrorMessage,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.red,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Login Button - matches your image
                              Container(
                                width: 200,
                                height: 45,
                                child: ElevatedButton(
                                  onPressed: handleSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Color.fromRGBO(233, 20, 4, 1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          15), // More rounded
                                    ),
                                    elevation: 0,
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'Poppins',
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


















// import 'dart:async';
// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:leister_app/DBServices/LoginLoggedService.dart';
// import 'package:leister_app/DBServices/RoleService.dart';
// import 'package:leister_app/DBServices/ServiceLayerService/LoginService.dart';
// import 'package:leister_app/DBServices/UserMappingService.dart';
// import 'package:leister_app/Dashboard.dart';
// import 'package:leister_app/LoginChangePassword/LoginChangePassword.dart';
// import 'package:leister_app/LoginSplash.dart';
// import 'package:leister_app/Profile/Change_password.dart';
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'DBServices/ServiceLayerService/FCMTokenService.dart';

// void main() {
//   runApp(LoginApp());
// }

// class LoginApp extends StatefulWidget {
//   @override
//   _LoginAppState createState() => _LoginAppState();
// }

// class _LoginAppState extends State<LoginApp> {
//   final TextEditingController _usernameController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _cardCodeController = TextEditingController();
//   String usernameErrorMessage = '';
//   String passwordErrorMessage = '';
//   // String sessionId = ""; // Variable to store the SessionId
//   // Timer? sessionTimer; // Timer for periodic API calls
//   bool isAuthenticated = false;
//   List<Map<String, dynamic>> filteredOutstanding = [];
//   Future<String?> getDeviceId() async {
//     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

//     if (Platform.isAndroid) {
//       AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
//       return androidInfo.id; // Unique Android device ID
//     } else if (Platform.isIOS) {
//       IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
//       return iosInfo.identifierForVendor; // Unique iOS device ID
//     }
//     return null;
//   }
//   String costCenter='';
//   @override
//   void initState() {
//     super.initState();
//     costCenter=_usernameController.text;
//     // fetchUserMapping(_usernameController.text);
//     print('----costCenter---${costCenter}');


//   }
//   void sendTokenToBackend(String userId, String fcmToken, String salespersonCode, String deviceId,String source) {
//     FCMTokenService.addToken(userId, fcmToken, salespersonCode, deviceId,source);
//   }
//   Map<String, dynamic> userMappingData = {};
//   List<String> blinedata = [];
//   List<String> groupNameData = [];

//   Future<void> fetchUserMapping(String costCenter) async {
//     try {
//       final response = await UserMappingService.selectusermaping(costCenter);
//       var responseBody = jsonDecode(response.body);

//       if (response.statusCode == 200) {
//         print('=======responseBody=====${responseBody}');

//         setState(() {
//           userMappingData = responseBody;
//           blinedata = List<String>.from(responseBody['rules']['U_BLine']);
//           groupNameData = List<String>.from(responseBody['rules']['GroupName']);
//         });
//         // final prefs = await SharedPreferences.getInstance();
//         // await prefs.setStringList('blinedata', blinedata);
//         // await prefs.setStringList('groupNameData', groupNameData);

//         print('=======blinedata=====${blinedata}');
//       } else {
//         print('Failed to retrieve user mapping: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Exception occurred while retrieving user mapping: $error');
//     }
//   }

//   @override
//   void dispose() {
//     //  sessionTimer?.cancel(); // Cancel the timer when the widget is disposed
//     super.dispose();
//   }

//   String bline = "";
//   String region = "";
//   String regionCode = "";
//   String salesPersonCode = "";
//   String CardCode ="";
//   String name = "";
//   String mobile = "";
//   String email = "";
//   String employeeID ="";
//   String salesCode ="";
//   String role = "";
//   String empId ="";
//   String empCode ="";
//   String branch = "";
//   String dateofjoin = "";
//   String firstName = "";
//   String JobTitle = "";
//   String password = "";
//   String source ="MOBILE";

//   String salesPersonCodefetchNotifications = "";
//   String loggedIn = "loggedIn";
//   Future<void> fetchUserFlutter(costCenter,loggedIn) async {
//     try {
//       final response = await LoginLoggedService.selectLogin(costCenter, loggedIn);

//       if (response.statusCode == 200) {
//         final responseData = jsonDecode(response.body);

//         if (responseData == true) {
//           Navigator.of(context).push(
//             MaterialPageRoute(
//               builder: (context) => DashboardScreen(
//                 // OutstandingId: cardCode,
//                 // customername: cardName,
//               ),
//             ),
//           );
//         } else {

//           Navigator.of(context).push(
//             MaterialPageRoute(
//               builder: (context) => LoginChangePassword(
//                 // OutstandingId: cardCode,
//                 // customername: cardName,
//               ),
//             ),
//           );
//         }
//       } else {
//         print('Failed to retrieve user login status: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Exception occurred while checking login status: $error');
//     }
//   }
//   Future<void> handleLogin(BuildContext context) async {
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       final response = await LoginService.addLoginPrefer(_usernameController.text);

//       if (response.statusCode == 200) {
//         final responseData = jsonDecode(response.body);
//         if (responseData.containsKey('value') && responseData['value'] is List) {
//           final List<dynamic> values = responseData['value'];
// // print('--------*values---------*${values}');
//           // final user = values.firstWhere(
//           //       (item) => item['Code'] == _usernameController.text &&
//           //       item['Password'] == _passwordController.text &&
//           //           item['MobileAppStatus']=="Y",

//           //   orElse: () => null,
//           // );
//           final user = values.firstWhere(
//   (item) =>
//       item['Code'].toString().trim() == _cardCodeController.text.trim() &&
//       item['Password'].toString().trim() == _passwordController.text.trim() &&
//       item['MobileAppStatus'].toString().trim().toUpperCase() == "Y",
//   orElse: () => null,
// );


//           final ralfhusername = _cardCodeController.text;
//           await prefs.setString('ralfhusername', ralfhusername);
//           print('---------ralfhusername------$ralfhusername');

//           if (user != null) {
//             if (user['MobileAppStatus'] != "Y") {
//               showDialog(
//                 context: context,
//                 builder: (BuildContext context) {
//                   return AlertDialog(
//                     title: Text("Inactive User"),
//                     content: Text(
//                       "Your account is inactive. Please contact admin.",
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                         child: Text("OK"),
//                       ),
//                     ],
//                   );
//                 },
//               );
//               return; // Stop login flow
//             }
//             // final allowedCostCenters = [
//             //   'LI-0301',
//             //   'LI-0286',
//             //   'LI-0293',
//             //   'LI-0025',
//             //   'LI-0121',
//             //   'LI-0164',
//             //   'LI-0197',
//             //   'LI-0221',
//             //   'LI-0289',
//             //   'LI-0209',
//             //   'LI-0297',
//             //   'LI-0300',
//             //   'LI-0292',
//             //   'LI-0002',
//             //   'LI-0014',
//             //   'LI-0039',
//             //   'LI-0051',
//             //   'LI-0053',
//             //   'LI-0083',
//             //   'LI-0117',
//             //   'LI-0137',
//             //   'LI-0179',
//             //   'LI-0254',
//             //   'LI-0258',
//             //   'LI-0259',
//             //   'LI-0269',
//             //   'LI-0270',
//             //   'LI-0280',
//             //   'LI-0283',
//             //   'LI-0294',
//             //   'LI-0298',
//             //   'LI-0299',
//             //   'LI-0285',
//             //   'LI-0224',
//             //   'LI-0210',
//             //   'LI-0225',
//             //   'LI-0229',
//             //   'LI-0252',
//             //   'LI-0263',
//             //   'LI-0266',
//             //   'LI-0267',
//             //   'LI-0288',
//             //   'LI-0274',
//             //   'LI-0304',
//             //   'LI-0306',
//             //   'LI-0307',
//             //   'LI-0313',
//             //   'LI-0303','LI-0315','LI-0309', 'LI-0312', 'LI-0314',
//             // ];
//             //
//             // // ✅ Restrict login to allowed CostCenters
//             // if (!allowedCostCenters.contains(user['CostCenter'])) {
//             //   showDialog(
//             //     context: context,
//             //     builder: (BuildContext context) {
//             //       return AlertDialog(
//             //         title: Text("Access Denied"),
//             //         content: Text("You do not have access to this application."),
//             //         actions: [
//             //           TextButton(
//             //             onPressed: () {
//             //               Navigator.pop(context);
//             //             },
//             //             child: Text("OK"),
//             //           ),
//             //         ],
//             //       );
//             //     },
//             //   );
//             //   return; // 🚫 Stop login flow
//             // }
//           // ✅ Proceed with login
//             bline = user['BusinessLine']?.toString() ?? '';
//             CardCode = user['CostCenter']?.toString() ?? '';
//             region = user['RegionName']?.toString() ?? 'null';
//             // salesPersonCode = user['SalesPersonCode']?.toString() ?? '';
//             // String? salesPersonCode = '';
//             // if (user['SalesPersonCode'] != null && user['SalesPersonCode'].toString() != '0') {
//             //   salesPersonCode = user['SalesPersonCode'].toString();
//             // }
//             salesPersonCode = user['SalesPersonCode']?.toString() ?? 'null';
//             salesPersonCodefetchNotifications = user['SalesPersonCode']?.toString() ?? '';
//             regionCode = user['RegionCode']?.toString() ?? '';
//             name = user['Name']?.toString() ?? 'null';
//             mobile = user['Mobile']?.toString() ?? 'null';
//             role = user['Role']?.toString() ?? 'null';
//             email = user['Email']?.toString() ?? '';
//             employeeID = user['EmployeeID']?.toString() ?? 'null';
//             // salesCode = user['EmployeeID']?.toString() ?? 'null';

//             empId = user['EMPID']?.toString() ?? 'null';
//             branch = user['Branch']?.toString() ?? 'null';
//             empCode = user['EMPCode']?.toString() ?? 'null';
//             dateofjoin = user['DOJ']?.toString() ?? 'null';
//             firstName = user['FirstName']?.toString() ?? 'null';
//             JobTitle = user['JobTitle']?.toString() ?? 'null';
//             password = user['Password']?.toString() ?? 'null';

//             final username = _usernameController.text;

//             await prefs.setString('empId', empId);
//             await prefs.setString('salesPersonCodefetchNotifications', salesPersonCodefetchNotifications);
//             await prefs.setString('bline', bline);
//             await prefs.setString('region', region);
//             // await prefs.setString('salesPersonCode', salesPersonCode);
//             await prefs.setString('salesPersonCode', salesPersonCode );
//             await prefs.setString('password', password );

//             await prefs.setString('CardCode', CardCode);
//             await prefs.setString('regionCode', regionCode);
//             await prefs.setString('name', name);
//             await prefs.setString('mobile', mobile);
//             await prefs.setString('email', email);
//             await prefs.setString('role', role);
//             await prefs.setString('employeeID', employeeID);
//             await prefs.setString('branch', branch);
//             await prefs.setString('empCode', empCode);
//             await prefs.setString('dateofjoin', dateofjoin);
//             await prefs.setString('firstName', firstName);
//             await prefs.setString('username', username);
//             await prefs.setString('JobTitle', JobTitle);

//             print('---------handleLogin------$CardCode');
//             print('---------salesPersonCodesalesPersonCode------$salesPersonCode');
//             print('Saved JobTitle during login: $JobTitle');

//             await prefs.setBool('isAuthenticated', true);
//             print('---------handleLogin------$user');

//             await addRole(user);
//             // print('---------User1------$user');

//             await prefs.setStringList('blinedata', blinedata);
//             await prefs.setStringList('groupNameData', groupNameData);
//             print('-------blinedata------$blinedata');
//             print('-------blinedata------$groupNameData');
//             String? token = await FirebaseMessaging.instance.getToken();
//             String? deviceId = await getDeviceId();

//             if (CardCode.isNotEmpty &&
//                 salesPersonCode.isNotEmpty &&
//                 token != null &&
//                 token.isNotEmpty &&
//                 deviceId != null) {
//               sendTokenToBackend(CardCode, token, salesPersonCode, deviceId,source);
//             } else {
//               print("⚠️ Missing required parameters: CardCode: $CardCode, SalesPersonCode: $salesPersonCode, Token: $token, DeviceID: $deviceId");
//             }

//             // Navigator.pushAndRemoveUntil(
//             //   context,
//             //   MaterialPageRoute(builder: (context) => DashboardScreen()),
//             //       (Route<dynamic> route) => false,
//             // );
//             fetchUserFlutter(_usernameController.text,loggedIn);
//           }
//           else {
//             showDialog(
//               context: context,
//               builder: (BuildContext context) {
//                 return AlertDialog(
//                   title: Text("Login Failed"),
//                   content: Text("Invalid credentials. Please try again."),
//                   actions: [
//                     TextButton(
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                       child: Text("OK"),
//                     ),
//                   ],
//                 );
//               },
//             );
//           }
//         }
//       }
//     } catch (error) {
//       print("❌ Error during login: $error");
//     }
//   }



//   Future<void> addRole(Map<String, dynamic> userData) async {
//     if (userData.isEmpty) {
//       print("User data not found!");
//       print('*********${userData}');
//       return;
//     }

//     final Map<String, dynamic> data = {
//       "userId": userData["CostCenter"],
//       "bline": userData["BusinessLine"],
//       "groupcode": userData["RegionName"],
//       "createdSalespersoncode": userData["SalesPersonCode"],
//       "userRoleMapping": [
//         {
//           "assignrole": userData["Role"],
//           "assignrolecode": userData["Role"],
//           "userId": userData["CostCenter"],
//           "usercode": userData["SalesPersonCode"],
//           "status": userData["Active"] == "Y" ? 1 : 0,
//           "bline": userData["BusinessLine"],
//           "groupcode": userData["RegionName"],
//           "createdSalespersoncode": userData["SalesPersonCode"],
//           "createdAt": DateTime.now().toIso8601String(),
//         }
//       ],
//       "userReportingTo": [
//         {
//           "userReporingname": userData["Name"],
//           "userReportingcode": userData["CostCenter"],
//           "userId": userData["CostCenter"],
//           "usercode": userData["SalesPersonCode"],
//           "userRole": userData["Role"],
//           "regioncode": userData["RegionCode"],
//           "status": userData["Active"] == "Y" ? 1 : 0,
//           "bline": userData["BusinessLine"],
//           "groupcode": userData["RegionName"],
//           "createdSalespersoncode": userData["SalesPersonCode"],
//           "createdAt": DateTime.now().toIso8601String(),
//         }
//       ]
//     };

//     print("----------------------data: $data");


//     try {
//       final response = await RoleService.Addrolemappingdefault(data);

//       if (response.statusCode == 200) {
//         print("Role added successfully: ${response.body}");
//       } else {
//         //print("Error adding role: ${response.statusCode} - ${response.body}");
//       }
//     }catch (error) {
//       //print("Error adding role: $error");
//     }
//   }
//   void handleSubmit() {
//     setState(() {
//       if (_cardCodeController.text.isEmpty) {
//         usernameErrorMessage = 'Please Enter Username';
//       } else {
//         usernameErrorMessage = '';
//       }
//       if (_passwordController.text.isEmpty) {
//         passwordErrorMessage = 'Please Enter Password';
//       } else {
//         passwordErrorMessage = '';
//       }
//     });

//     if (usernameErrorMessage.isEmpty && passwordErrorMessage.isEmpty) {
//       handleLogin(context);
//     }
//   }

//   void _logout() async {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) =>  LoginApp()),
//     );
//   }
//   bool _isPasswordVisible = false;

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         // Navigator.pushAndRemoveUntil(
//         //   context,
//         //   MaterialPageRoute(builder: (context) => LoginSplash()),
//         //       (Route<dynamic> route) => false,
//         // );
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (context) => LoginSplash(
//               // OutstandingId: cardCode,
//               // customername: cardName,
//             ),
//           ),
//         );
//         return false; // Prevent the default back button action
//       },
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         body: SingleChildScrollView(
//           child: Container(
//             child: Column(
//               children: [
//                 Image.asset(
//                   'assets/Logo.png', // Replace with your image path
//                 ),
//                 const SizedBox(height: 20),
//                 Padding(
//                   padding: const EdgeInsets.only(left: 16.0, right: 16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start, // Align all items to the left
//                     children: [
//                       const Text(
//                         'LTIN SALES',
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                       const SizedBox(height: 40),

//                       // Employee ID Label
//                       const Text(
//                         'Employee ID',
//                         style: TextStyle(
//                           fontSize: 20,
//                           color: Colors.black,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                       const SizedBox(height: 10),

//                       // Employee ID TextField
//                       Container(
//                         height: 55,
//                         decoration: BoxDecoration(
//                           color: Color(0xFFE6E6E6), // Gray background color
//                           borderRadius: BorderRadius.circular(30), // Apply border radius of 30
//                         ),
//                         child:

//                         TextField(
//                           controller: _cardCodeController,
//                           decoration: InputDecoration(
//                             contentPadding: EdgeInsets.all(15.0),
//                             border: InputBorder.none,
//                             hintText: 'Username',
//                           ),
//                           cursorColor: Color(0xFFB40028),
//                           onChanged: (value) {
//                             setState(() {
//                               usernameErrorMessage = value.isEmpty
//                                   ? 'Please Enter Username'
//                                   : '';
//                               if (value.isNotEmpty && _passwordController.text.isEmpty) {
//                                 passwordErrorMessage = 'Please Enter Password';
//                               }
//                               if (value == 'ralfh@gmail.com') {
//                                 _usernameController.text = 'LI-0286';
//                               } else {
//                                 _usernameController.text = value; // or keep previous value
//                               }
//                             });
//                             fetchUserMapping(_usernameController.text);

//                           },
//                         ),
//                       ),

//                       Padding(
//                         padding: EdgeInsets.fromLTRB(20, 9, 0, 0), // Add left margin
//                         child: Align(
//                           alignment: Alignment.topLeft,
//                           child: Text(
//                             usernameErrorMessage,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.red,
//                               fontFamily: 'Poppins',
//                             ),
//                           ),
//                         ),
//                       ),
//                       // Password Label
//                       const Text(
//                         'Password',
//                         style: TextStyle(
//                           fontSize: 20,
//                           color: Colors.black,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Container(
//                         height: 55,
//                         decoration: BoxDecoration(
//                           color: Color(0xFFE6E6E6), // Gray background color
//                           borderRadius: BorderRadius.circular(30), // Apply border radius of 30
//                         ),
//                         child: TextField(
//                           controller: _passwordController,
//                           obscureText: !_isPasswordVisible,
//                           decoration: InputDecoration(
//                             contentPadding: EdgeInsets.all(15.0),
//                             border: InputBorder.none,
//                             hintText: 'Password',
//                             suffixIcon: IconButton(
//                               icon: Icon(
//                                 _isPasswordVisible ? Icons.visibility : Icons.visibility_off,size: 20,
//                                 color: Colors.grey,
//                               ),
//                               onPressed: () {
//                                 setState(() {
//                                   _isPasswordVisible = !_isPasswordVisible;
//                                 });
//                               },
//                             ),
//                           ),
//                           cursorColor: Color(0xFFB40028),
//                           onChanged: (value) {
//                             setState(() {
//                               passwordErrorMessage = value.isEmpty && _usernameController.text.isNotEmpty
//                                   ? 'Please Enter Password'
//                                   : '';
//                             });
//                           },
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.only(right: 93),
//                         child: Align(
//                           child: Text(
//                             passwordErrorMessage,
//                             style: TextStyle(
//                               fontSize: 16,
//                               color: Colors.red,
//                               fontFamily: 'Poppins',
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 40),
//                       Align(
//                         child: Container(
//                           height: 55, // Set the height explicitly
//                           width: double.infinity, // Full width
//                           child: OutlinedButton(
//                             onPressed:handleSubmit,
//                             style: OutlinedButton.styleFrom(
//                               side: const BorderSide(color: Colors.red, width: 3), // Border width 3
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(30), // Rounded corners
//                               ),
//                               backgroundColor: const Color(0x33DB1815), // Background color with opacity
//                             ),
//                             child: const Text(
//                               "Login",
//                               style: TextStyle(
//                                 fontSize: 22,
//                                 color: Color(0xFFDB1815), // Custom red color for text
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
