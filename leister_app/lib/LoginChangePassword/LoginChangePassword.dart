import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ServiceLayerService/ProfileService.dart';
import 'package:leister_app/Login.dart';
import 'package:leister_app/LoginChangePassword/LoginVerifyPassword.dart';
import 'package:leister_app/Profile/OTP_Verify.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../DBServices/passwordService.dart';

class LoginChangePassword extends StatefulWidget {
  @override
  _LoginChangePasswordState createState() => _LoginChangePasswordState();
}

class _LoginChangePasswordState extends State<LoginChangePassword> {
  TextEditingController emailController = TextEditingController();
  String emailError = '';
  String? employeeID;

  @override
  void initState() {
    super.initState();
    loadEmail();
  }
  bool isEmailReadOnly = false; // Add this at the top of your _LoginChangePasswordState

  Future<void> loadEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedEmail = prefs.getString('email');
    print('-------Email Change----------${storedEmail}');
    employeeID = prefs.getString('employeeID') ?? '';

    setState(() {
      if (storedEmail == null || storedEmail.isEmpty) {
        emailController.text = "";
        isEmailReadOnly = false; // Allow user to type
      } else {
        emailController.text = storedEmail;
        isEmailReadOnly = true; // Prevent editing
      }
    });
  }


  // Future<void> loadEmail() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String storedEmail = prefs.getString('email') ?? '';
  //   print('-------Email Change----------${storedEmail}');
  //   setState(() {
  //     emailController.text = storedEmail;
  //   });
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
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void handleSubmit() {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        emailError = 'Please Enter Email';
      });
      return;
    }

    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
      setState(() {
        emailError = 'Please Enter Valid Email';
      });
      return;
    }

    setState(() {
      emailError = '';
    });

    handleUpdate();
  }
  String _responseMessage="";
  bool buttondisable = false;
  String? useremployeeId;
  Future<void> handleAdd(employeeID) async {
    setState(() {
      buttondisable = true;
    });

    try {

      final data = {
        "eMail":emailController.text.trim()
      };

      print('-------Add data-----$data');
      final response = await ProfileService.selectProfile(employeeID,data);
      // print('-------response-----$response');

      if (response.statusCode == 204) {
      await  handleUpdate();
      } else {
        final responseData = jsonDecode(response.body);
        setState(() {
          _responseMessage = responseData['details']?['error']?['message']?['value'] ??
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

  Future<void> handleUpdate() async {
    setState(() {
      buttondisable = true;
    });

    final email = emailController.text.trim();

    try {
      final response = await PasswordService.sendOTP(email); // Call API

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OTP sent successfully!')),
        );

        await Future.delayed(Duration(seconds: 1));
        if (!mounted) return; // Ensure context is still valid
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => LoginOtpVerify(email: email),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP. Please try again.')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Try again later.')),
      );
    } finally {
      setState(() {
        buttondisable = false;
      });
    }
  }


  @override

    Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LoginApp(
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
            'Change Password',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => LoginApp(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
        children: [
          Center(
            child: Image.asset(
              'assets/otp.png',
              height: 150,
              width: 150,
            ),
          ),
          SizedBox(height: 20),
          Center(
            child: Text(
              "OTP Verification",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              "We will send you a one-time\npassword to your Email",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontFamily: 'Poppins',
                color: Colors.black54,
              ),
            ),
          ),
          SizedBox(height: 50),
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              'Email',
              style: TextStyle(
                fontSize: 15,
                fontFamily: 'Poppins',
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(height: 5),
          Theme(
            data: ThemeData(
                textSelectionTheme: TextSelectionThemeData(
                  cursorColor: Color(0xffB40028),
                )
            ),
            child: SizedBox(
              height: 75.0,
              child: Column(
                children: [
                  TextField(
                    controller: emailController,
                    // readOnly: isEmailReadOnly, // <-- control editing

                    // readOnly: true,
                    // onChanged: (value) {
                    //   setState(() {
                    //     emailError = '';
                    //   });
                    // },
                    onChanged: (value) {
                      setState(() {
                        emailError = ''; // Clear any error message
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
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        emailError,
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
          SizedBox(height: 20),
          SizedBox(
            height: 45,
            child: ElevatedButton(
              onPressed: buttondisable ? null : handleSubmit, // Disable button if buttondisable is true
              style: ElevatedButton.styleFrom(
                backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                foregroundColor: Colors.white,
                textStyle: TextStyle(
                  fontSize: 17,
                  fontFamily: 'Poppins',
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              child: Text('Get OTP'),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
