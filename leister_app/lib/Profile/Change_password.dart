import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:leister_app/Profile/OTP_Verify.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../DBServices/passwordService.dart';

class ChangePassword extends StatefulWidget {
  @override
  _ChangePasswordState createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  TextEditingController emailController = TextEditingController();
  TextEditingController email = TextEditingController();
  String emailError = '';

  @override
  void initState() {
    super.initState();
    loadEmail();
  }
  bool isEmailReadOnly = false; // Add this at the top of your _LoginChangePasswordState

  Future<void> loadEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedEmail = prefs.getString('userEmail');
    String? storedEmail1 = prefs.getString('userEmail');

    if (storedEmail == null || storedEmail.isEmpty) {
      emailController.text = "";
      // isEmailReadOnly = true; // Set the text to empty if no email is stored
    } else {
      setState(() {
        emailController.text = storedEmail; // Load the email into the controller
        // isEmailReadOnly = false;
      });
    }
    isEmailReadOnly = (storedEmail1 != null && storedEmail1.isNotEmpty);
  }

  // Future<void> loadEmail() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String storedEmail = prefs.getString('email') ?? '';
  //   print('-------Email Change----------${storedEmail}');
  //   setState(() {
  //     emailController.text = storedEmail;
  //   });
  // }

  void handleSubmit() {
    // final email = emailController.text.trim();
    //
    // if (email.isEmpty) {
    //   setState(() {
    //     emailError = 'Please Enter Email';
    //   });
    //   return;
    // }
    //
    // if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
    //   setState(() {
    //     emailError = 'Please Enter Valid Email';
    //   });
    //   return;
    // }
    //
    // setState(() {
    //   emailError = '';
    // });

    handleAdd();
  }
  bool buttondisable = false;
  Future<void> handleAdd() async {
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

        Future.delayed(Duration(seconds: 1), () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>OtpVerify(email: email)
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
    finally {
      setState(() {
        buttondisable = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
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
                    readOnly: isEmailReadOnly,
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
    );
  }
}
