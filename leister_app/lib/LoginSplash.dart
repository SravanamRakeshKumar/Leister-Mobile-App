import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Login.dart';
import 'DBServices/ServiceLayerService/FCMTokenService.dart';

class LoginSplash extends StatefulWidget {
  @override
  _LoginSplashState createState() => _LoginSplashState();
}

class _LoginSplashState extends State<LoginSplash> {
  bool isLoading = true; // Track loading state
  String source = "MOBILE";

  @override
  void initState() {
    super.initState();
    _startSplashSequence();
    getTokenAndSend();
  }

  Future<void> getTokenAndSend() async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      String? deviceId = await getDeviceId();

      if (token != null && token.isNotEmpty && deviceId != null) {
        print("⚠️ Get FCM token: $token");
        print("⚠️ Device ID: $deviceId");
        storeAndSendToken(token, deviceId);
      } else {
        print("⚠️ Unable to get FCM token or device ID.");
      }
    } catch (e) {
      print("❌ Error fetching FCM token: $e");
    }
  }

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

  void storeAndSendToken(String token, String deviceId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('CardCode');
    String? salespersonCode =
        prefs.getString('salesPersonCodefetchNotifications');

    if (userId != null && userId.isNotEmpty && salespersonCode != null) {
      sendTokenToBackend(userId, token, salespersonCode, deviceId, source);
    } else {
      print("⚠️ User ID is null or empty. Cannot send token.");
    }
  }

  void sendTokenToBackend(String userId, String fcmToken,
      String salespersonCode, String deviceId, String source) {
    FCMTokenService.addToken(
        userId, fcmToken, salespersonCode, deviceId, source);
  }

  Future<void> _startSplashSequence() async {
    await Future.delayed(Duration(seconds: 3));
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isAuth = prefs.getBool('isAuthenticated') ?? false;

    if (isAuth) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    } else {
      setState(() {
        isLoading = false; // Stop loading
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image (contains LEISTER and Sales Portal)
          Image.asset(
            'assets/login.jpg',
            fit: BoxFit.cover,
          ),

          // Loading indicator or Get Started button
          Positioned(
            bottom: 80, // Position button at bottom with some margin
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (isLoading)
                  // Loading Indicator
                  Container(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else
                  // Get Started Button
                  Container(
                    width: 200,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => LoginApp()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFB40028), // Red color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 5,
                        shadowColor: Colors.black.withOpacity(0.3),
                      ),
                      child: Text(
                        "Get Started",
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}























// import 'dart:async';
// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:leister_app/Dashboard.dart';
// import 'package:leister_app/Login.dart';
// import 'DBServices/ServiceLayerService/FCMTokenService.dart';

// class LoginSplash extends StatefulWidget {
//   @override
//   _LoginSplashState createState() => _LoginSplashState();
// }

// class _LoginSplashState extends State<LoginSplash> {
//   bool isLoading = true; // Track loading state
//   String source = "MOBILE";
//   @override
//   void initState() {
//     super.initState();
//     //NotificationService.initialize();
//     // fetchAndStoreSessionId();
//     _startSplashSequence();

//     getTokenAndSend(); // Ensure token is fetched before sending
//   }

//   Future<void> getTokenAndSend() async {
//     try {
//       String? token = await FirebaseMessaging.instance.getToken();
//       String? deviceId = await getDeviceId(); // Get device ID

//       if (token != null && token.isNotEmpty && deviceId != null) {
//         print("⚠️ Get FCM token:*************************************************************** $token");
//         print("⚠️ Device ID:************************************************************************ $deviceId");
//         storeAndSendToken(token, deviceId);
//       } else {
//         print("⚠️ Unable to get FCM token or device ID.");
//       }
//     } catch (e) {
//       print("❌ Error fetching FCM token: $e");
//     }
//   }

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

//   void storeAndSendToken(String token, String deviceId) async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? userId = prefs.getString('CardCode'); // Retrieve stored userId
//     String? salespersonCode = prefs.getString('salesPersonCodefetchNotifications'); // Retrieve salesperson code

//     if (userId != null && userId.isNotEmpty && salespersonCode != null) {
//       sendTokenToBackend(userId, token, salespersonCode, deviceId,source);
//     } else {
//       print("⚠️ User ID is null or empty. Cannot send token.");
//     }
//   }

//   void sendTokenToBackend(String userId, String fcmToken, String salespersonCode, String deviceId, String source) {
//     FCMTokenService.addToken(userId, fcmToken, salespersonCode, deviceId,source);
//   }


//   // Future<void> fetchAndStoreSessionId() async {
//   //   try {
//   //     final data = {
//   //       "CompanyDB": "ZAIS_TEST",
//   //       "Password": "1290",
//   //       "UserName": "manager"
//   //     };
//   //
//   //     final response = await LoginService.getSessionId(data);
//   //     if (response.statusCode == 200) {
//   //       final responseData = jsonDecode(response.body);
//   //       sessionId = responseData['SessionId'] ?? ""; // Safely extract SessionId
//   //
//   //       if (sessionId.isNotEmpty) {
//   //         SharedPreferences prefs = await SharedPreferences.getInstance();
//   //         await prefs.setString('sessionId', sessionId);
//   //         print("SessionId updated: $sessionId");
//   //       } else {
//   //         print("SessionId is missing in the response");
//   //       }
//   //     } else {
//   //       print("Failed to fetch SessionId: ${response.body}");
//   //     }
//   //   } catch (error) {
//   //     print("Error during GetSessionId: $error");
//   //   }
//   // }
//   //Timer? sessionTimer;
//   // void startSessionIdTimer() {
//   //   sessionTimer = Timer.periodic(Duration(minutes: 30), (timer) {
//   //     fetchAndStoreSessionId();
//   //   });
//   // }
//   Future<void> _startSplashSequence() async {
//     await Future.delayed(Duration(seconds: 3)); // 3-second splash delay
//     _checkAuthStatus();
//   }

//   void _checkAuthStatus() async {
//     final prefs = await SharedPreferences.getInstance();
//     final bool isAuth = prefs.getBool('isAuthenticated') ?? false;

//     if (isAuth) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => DashboardScreen()),
//         // MaterialPageRoute(builder: (context) => LoginApp()),

//       );
//     } else {
//       setState(() {
//         isLoading = false; // Stop loading
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Image.asset(
//             'assets/login.jpeg',
//             fit: BoxFit.cover,
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start, // Align left
//               children: [
//                 SizedBox(height: 80), // Space from top
//                 Text(
//                   "LTIN",
//                   style: TextStyle(
//                     fontSize: 48,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   "SALES",
//                   style: TextStyle(
//                     fontSize: 48,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 SizedBox(height: 50),

//                 if (isLoading)
//                   Expanded(
//                     child: Center(
//                       child: CircularProgressIndicator(color: Colors.red),
//                     ),
//                   )
//                 else
//                   OutlinedButton(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => LoginApp()),
//                       );
//                     },
//                     style: OutlinedButton.styleFrom(
//                       side: BorderSide(color: Colors.red, width: 5),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       padding: EdgeInsets.symmetric(vertical: 14, horizontal: 50),
//                       minimumSize: Size(200, 60),
//                       backgroundColor: Color(0x33DB1815),
//                     ),
//                     child: Text(
//                       "Login",
//                       style: TextStyle(
//                         fontSize: 28,
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
