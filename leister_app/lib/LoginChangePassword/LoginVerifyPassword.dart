import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Login.dart';
import 'package:leister_app/LoginChangePassword/LoginUpdatePassword.dart';
import 'package:leister_app/Profile/OTP_Update.dart';
import 'package:flutter/services.dart';
import 'dart:async';

import '../DBServices/passwordService.dart';

class LoginOtpVerify extends StatefulWidget {
  final String email;
  @override
  LoginOtpVerify({
    required this.email
  });
  @override
  _LoginOtpVerifyState createState() => _LoginOtpVerifyState();
}

class _LoginOtpVerifyState extends State<LoginOtpVerify> {
  int remainingTime = 60;
  Timer? _timer;
  bool isResendEnabled = false;
  @override
  void initState() {
    super.initState();
    _startTimer();
  }
  void _startTimer() {
    setState(() {
      isResendEnabled = false; // Disable the "Resend OTP" button initially
    });

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();
        setState(() {
          isResendEnabled = true; // Enable the "Resend OTP" button
        });
      }
    });
  }

  void _resendOtp() {
    setState(() {
      otpController1.clear();
      otpController2.clear();
      otpController3.clear();
      otpController4.clear();
      remainingTime = 60; // Reset the timer
      isResendEnabled = false; // Disable resend button
    });

    _startTimer(); // Restart countdown
    sendOTP(); // Send new OTP
  }


  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return "${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}s";
  }
  TextEditingController otpController1 = TextEditingController();
  TextEditingController otpController2 = TextEditingController();
  TextEditingController otpController3 = TextEditingController();
  TextEditingController otpController4 = TextEditingController();
  TextEditingController otpController5 = TextEditingController();
  TextEditingController otpController6 = TextEditingController();

  // FocusNodes for the OTP fields
  FocusNode focusNode1 = FocusNode();
  FocusNode focusNode2 = FocusNode();
  FocusNode focusNode3 = FocusNode();
  FocusNode focusNode4 = FocusNode();
  FocusNode focusNode5 = FocusNode();
  FocusNode focusNode6 = FocusNode();
  @override
  void dispose() {
    otpController1.dispose();
    otpController2.dispose();
    otpController3.dispose();
    otpController4.dispose();
    otpController5.dispose();
    otpController6.dispose();
    focusNode1.dispose();
    focusNode2.dispose();
    focusNode3.dispose();
    focusNode4.dispose();
    focusNode5.dispose();
    focusNode6.dispose();
    _timer?.cancel();
    super.dispose();
  }
  void _validateAndSubmitOtp() {
    String otp = otpController1.text +
        otpController2.text +
        otpController3.text +
        otpController4.text +
        otpController5.text +
        otpController6.text;

    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please Enter OTP")),
      );
    } else {
      handleAdd(); // Proceed with OTP verification
    }
  }

  Future<void> handleAdd() async {
    String otp = otpController1.text +
        otpController2.text +
        otpController3.text +
        otpController4.text +
        otpController5.text +
    otpController6.text ;

    try {
      final response = await PasswordService.verifyOTP(widget.email, otp); // API call

      if (response.statusCode == 200) {
        print("OTP verified successfully!");
        showSuccessDialog(); // Show success alert
      } else {
        print("Failed to verify OTP: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid OTP. Please try again.')),
        );
      }
    } catch (error) {
      print("Error verifying OTP: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Try again later.')),
      );
    }
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by clicking outside
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/changepassword.png',
                height: 100,
                width: 100,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 20),
              Text(
                'Success!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Congratulations! You have been successfully authenticated.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => LoginUpdatePassword(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );
              },
              child: Text(
                'OK',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xffB40028),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> sendOTP() async {
    final email = widget.email;

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    try {
      final response = await PasswordService.sendOTP(email); // Call API

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OTP sent successfully!')),
        );

        // Delay to let snackbar appear before navigating
        Future.delayed(Duration(seconds: 1), () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>  LoginOtpVerify(email: email),
            ),
          );
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP. Please try again.')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Try again later.')),
      );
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
          return false; // Prevent the default back button action
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Color(0xffB40028),
            title: Text(
              'Change Password',
              style: TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontFamily: 'Poppins', // Set the text color of the app bar here
              ),
            ),
            leading:
            IconButton(
              icon: Icon(Icons.arrow_back),
              color: Colors.white,
              // onPressed: (){},
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => LoginApp(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );// Navigate back to RaiseTicket and remove previous routes
              },
            ),
          ),
          backgroundColor: Color(0xffF0F1F5),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
            children: [
              // Centered Image
              Center(
                child: Image.asset(
                  'assets/otp.png', // Replace with your image asset
                  height: 150,
                  width: 150,
                ),
              ),
              SizedBox(height: 20),
              // Centered Title Text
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
              // Centered Description Text
              Center(
                child: Text(
                  "Enter the OTP sent to ",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Poppins',
                    color: Colors.black54,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Center(
                child: Text(
                  ' ${widget.email}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Poppins',
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 40),
              // Four OTP Fields in Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildOtpField(
                      controller: otpController1,
                      focusNode: focusNode1,
                      nextFocusNode: focusNode2),
                  _buildOtpField(
                      controller: otpController2,
                      focusNode: focusNode2,
                      nextFocusNode: focusNode3),
                  _buildOtpField(
                      controller: otpController3,
                      focusNode: focusNode3,
                      nextFocusNode: focusNode4),
                  _buildOtpField(
                      controller: otpController4,
                      focusNode: focusNode4,
                      nextFocusNode: focusNode5),
        _buildOtpField(
            controller: otpController5,
            focusNode: focusNode5,
            nextFocusNode: focusNode6),
        _buildOtpField(
            controller: otpController6,
            focusNode: focusNode6,
            nextFocusNode: null),

                ],
              ),
              SizedBox(height: 30),
              // Resend Timer and Resend Option
              Center(
                child: Text(
                  _formatTime(remainingTime),
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Poppins',
                    color: Colors.black54,
                  ),
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive OTP? ",
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Poppins',
                      color: Colors.black54,
                    ),
                  ),
                  GestureDetector(
                    onTap: isResendEnabled ? _resendOtp : null,
                    child: Text(
                      "Resend OTP",
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: isResendEnabled ? Color(0xffB40028) : Colors.grey,                  ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40),
              SizedBox(
                height: 45,
                child: ElevatedButton(
                  onPressed: _validateAndSubmitOtp,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xffB40028),
                    foregroundColor: Colors.white,
                    textStyle: TextStyle(
                      fontSize: 17,
                      fontFamily: 'Poppins',
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                  child: Text('Verify OTP'),
                ),
              ),
            ],
          ),
        ));
  }

  // OTP Input Field Widget
  Widget _buildOtpField(
      {required TextEditingController controller,
        required FocusNode focusNode,
        required FocusNode? nextFocusNode}) {
    return Container(
      width: 50,
      height: 50,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        cursorColor: Color(0xffB40028),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          LengthLimitingTextInputFormatter(10), // Limit to 10 characters
          FilteringTextInputFormatter.digitsOnly, // Allow only digits
        ],

        maxLength: 1,
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.all(10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.black38),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Color(0xffB40028)),
          ),
          filled: true,
          fillColor: Color(0xffE1E2E3),
        ),
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
          color: Colors.black,
        ),
        onChanged: (value) {
          // Automatically move to the next field when a number is typed
          if (value.isNotEmpty) {
            if (nextFocusNode != null) {
              FocusScope.of(context).requestFocus(nextFocusNode);
            } else {
              FocusScope.of(context).unfocus(); // Dismiss the keyboard on the last field
            }
          }
        },
      ),
    );
  }
}
