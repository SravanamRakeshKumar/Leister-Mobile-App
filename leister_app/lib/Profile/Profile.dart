import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ServiceLayerService/FCMTokenService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/LoginService.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ProfileService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/Login.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
class Profile extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<Profile> {
  String name = "";
  String? userName;
  String? userEmail;
  String? userCostCenter;
  String? userMobile;
  String? useremployeeId;
  String? salesPersonCode;
  bool isLoading = true;

  late TextEditingController _emailController;
  bool buttondisable = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    loadUserData();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> handleLogin(name) async {
    try {
      final response = await LoginService.addLoginPrefer(name);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data.containsKey('value') && data['value'] is List &&
            data['value'].isNotEmpty) {
          final userData = data['value'][0];

          // Extract values
          setState(() {
            userName = userData['Name'];
            userEmail = userData['Email'];
            userCostCenter = userData['CostCenter'];
            userMobile = userData['Mobile'];
            useremployeeId = userData['EMPID'];
            isLoading = false;
          });

          // Store only email in SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userEmail', userEmail ?? '');
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      salesPersonCode =
          prefs.getString('salesPersonCodefetchNotifications') ?? '';

      name = prefs.getString('username') ?? 'null';
    });
    handleLogin(name);
  }

  Future<void> fetchDeActive() async {
    try {
      final Map<String, dynamic> data = {
        "userId": userCostCenter,
        "salespersonCode": salesPersonCode,
        "source": "MOBILE"
      };
      final response = await FCMTokenService.addDeActive(data);
      if (response.statusCode == 200) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginApp()),
              (Route<dynamic> route) => false,
        );
      } else {
        print('Failed to retrieve deactive: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving deactive: $error');
    }
  }

  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout!'),
          content: Text('Are You Sure You Want to Logout?', style: TextStyle(
            color: Colors.black,
            fontSize: 15, // Customize Ok button text color
          ),),
          actions: [
            TextButton(
              child: Text('Cancel',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 15, // Customize Ok button text color
                ),),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Ok', style: TextStyle(
                color: Colors.black,
                fontSize: 15, // Customize Ok button text color
              ),),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool(
                    'isAuthenticated', false); // 👈 reset auth status
                fetchDeActive();
                // Optionally clear other user data too
                // await prefs.clear();


              },
            ),
          ],
        );
      },
    );
  }

  String _responseMessage = "";

  Future<void> handleAdd(employeeID) async {
    setState(() {
      buttondisable = true;
    });

    try {
      final data = {
        "eMail": _emailController.text
      };

      print('-------Add data-----$data');
      final response = await ProfileService.selectProfile(employeeID, data);
      // print('-------response-----$response');

      if (response.statusCode == 204) {
        showEmailCustomDialog();
        handleLogin(name!);
      } else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage =
              responseData['details']?['error']?['message']?['value'] ??
                  "Failed to Profile";
        });
        print("Error Response Message: $_responseMessage");
        showAlert(_responseMessage);
      }
    } catch (error) {
      setState(() {
        _responseMessage = "Error: ${error.toString()}";
      });
      showAlert(_responseMessage);
    } finally {
      setState(() {
        buttondisable = false;
      });
    }
  }


  void showEmailCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success!'),
          content: Text('Email updated successfully!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Ok'),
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
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showEmailEditModal() {
    // If email exists, prefill; otherwise, start empty
    _emailController.text =
    (userEmail ?? "").toLowerCase() != "null" ? (userEmail ?? "") : "";
    String? errorEmail;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              insetPadding: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit Email',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xffB40028),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(Icons.close, color: Colors.grey),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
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
                      // Text('Email', style: TextStyle(color: Colors.black, fontSize: 16)),
                      SizedBox(height: 8),

                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Colors.grey.withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (_) {
                                  setModalState(() {
                                    errorEmail = null;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Enter Email',
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 12),
                                  border: InputBorder.none,
                                ),
                                cursorColor: Color(0xffB40028),

                              ),
                            ),
                          ],
                        ),
                      ),

                      if (errorEmail != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 5),
                          child: Text(
                            errorEmail!,
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),

                      SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttondisable
                                ? Colors.grey
                                : Color(0xffB40028),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: buttondisable
                              ? null
                              : () {
                            final newEmail = _emailController.text.trim();
                            if (newEmail.isEmpty) {
                              setModalState(() {
                                errorEmail = 'Please enter email';
                              });
                              return;
                            }

                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                                .hasMatch(newEmail)) {
                              setModalState(() {
                                errorEmail = 'Please enter a valid email';
                              });
                              return;
                            }

                            Navigator.pop(context);
                            handleAdd(useremployeeId);
                          },
                          child: Text('Save', style: TextStyle(
                              color: Colors.white, fontSize: 16)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF0F1F5),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xffB40028),
        ),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // Avatar
            const Center(
              child: CircleAvatar(
                backgroundColor: Color(0xffB40028),
                radius: 50,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),

            // Name
            Text(
              name,
              style: const TextStyle(fontSize: 17, color: Colors.grey),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(5, 5, 0, 10),
              child: Card(
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow('Name', userName ?? "null"),
                          _buildDetailRow('Cost Center', userCostCenter ??
                              "null"),
                          _buildDetailRow('Email', userEmail ?? "null"),
                          _buildDetailRow('Mobile No', userMobile ?? "null"),
                        ],
                      ),
                    ),

                    const Divider(
                      color: Color(0xffE7E9EE),
                      thickness: 2,
                      height: 0,
                    ),

                    Align(
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0, bottom: 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  size: 20, color: Color(0xffB40028)),
                              onPressed: () {
                                _showEmailEditModal(); // FIXED
                              },
                            ),
                            GestureDetector(
                              onTap: () {
                                _showEmailEditModal(); // Optional
                              },
                              child: const Text(
                                "Edit Email",
                                style: TextStyle(
                                  color: Color(0xffB40028),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // LOGOUT BUTTON
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 180),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffB40028),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                showCustomDialog();
              },
              child: const Text(
                "Logout",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.grey),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xffF0F1F5),
//       body: isLoading
//           ? Center(
//         child: CircularProgressIndicator(
//           color: Color(0xffB40028),
//         ),
//       )
//           : SingleChildScrollView(
//         child: Column(
//           children: [
//             SizedBox(height: 30),
//             Center(
//               child: CircleAvatar(
//                 backgroundColor: Color(0xffB40028),
//                 radius: 50,
//                 child: Icon(Icons.person, size: 50, color: Colors.white),
//               ),
//             ),
//             SizedBox(height: 20),
//             Text(
//               name,
//               style: TextStyle(fontSize: 17, color: Colors.grey),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(5, 5, 0, 10),
//               child: Card(
//                 color: Colors.white,
//                 elevation: 4,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(15),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildDetailRow('Name', userName ?? "null"),
//                       _buildDetailRow('Cost Center', userCostCenter ?? "null"),
//                       _buildDetailRow('Email', userEmail ?? "null", isEmail: true),
//                       _buildDetailRow('Mobile No', userMobile ?? "null"),
//                     ],
//                   ),
//                   Divider(
//                     color: Color(0xffE7E9EE),
//                     thickness: 2,
//                     height: 0,
//                   ),
//                   Align(
//                     alignment: Alignment.center,
//                     child: Padding(
//                       padding: const EdgeInsets.only(left: 0),
//                       child: Column(
//                         children: [
//                           Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               IconButton(
//                                 icon: Icon(Icons.edit, size: 20, color:Color(0xffB40028),),
//                                 onPressed: () {
//                                   _showEmailEditModal;
//
//                                 },
//                               ),
//                               GestureDetector(
//                                 onTap: () {
//                                 },
//                                 child: Text(
//                                   "Edit Email",
//                                   style: TextStyle(
//                                     color: Color(0xffB40028),
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//
//
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//
//       // 👇 Place the Logout button here
//         bottomNavigationBar: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(15, 0, 15, 180), // adjust last number for bottom spacing
//             child: SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xffB40028),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                 ),
//                 onPressed: () {
//                   showCustomDialog();
//                 },
//
//                 child: const Text(
//                   "Logout",
//                   style: TextStyle(fontSize: 16, color: Colors.white),
//                 ),
//               ),
//             ),
//           ),
//         ),
//
//     );
//   }
//
//
//   Widget _buildDetailRow(String label, String value, {bool isEmail = false}) {
//     return Padding(
//       // padding: const EdgeInsets.symmetric(vertical: 7.0),
//       padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     value,
//                     style: TextStyle(fontSize: 16),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 // if (isEmail)
//                 //   IconButton(
//                 //     icon: Icon(Icons.edit, size: 20, color:Color(0xffB40028),),
//                 //     onPressed: _showEmailEditModal,
//                 //   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
}
