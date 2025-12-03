import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Login.dart';
import 'package:leister_app/Profile/OTP_Verify.dart';
import 'package:leister_app/Profile/profile_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../DBServices/passwordService.dart';




class OtpUpdate extends StatefulWidget {
  @override
  OtpUpdateState createState() => OtpUpdateState();
}

class OtpUpdateState extends State<OtpUpdate> {
  String newpassword='';
  String reenterpassword = '';
  String newpasswordError='';
  String reenterpasswordError = '';

  TextEditingController reenterpasswordController = TextEditingController();
  TextEditingController newpasswordController = TextEditingController();
  TextEditingController requirementsController = TextEditingController();
  TextEditingController businesslineController = TextEditingController();
  TextEditingController cityController = TextEditingController();

  bool newPasswordVisible = false; // Track visibility of password
  bool reenterPasswordVisible = false;
  String? password;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  String? cardCode;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    password = prefs.getString('password') ?? '';

    print("Loaded cardCode: $cardCode");
  }
  // Track visibility of password
  void handleSubmit() {
    setState(() {
      newpasswordError = '';
      reenterpasswordError = '';

      String newPassword = newpasswordController.text.trim();
      String reenterPassword = reenterpasswordController.text.trim();

      // Regex to check:
      // - At least 6 characters
      // - At least one uppercase letter
      // - At least one lowercase letter
      // - At least one number
      // - At least one special character
      final passwordRegex = RegExp(
          r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{6,}$'
      );

      if (newPassword.isEmpty) {
        newpasswordError = 'Enter new password';
      } else if (!passwordRegex.hasMatch(newPassword)) {
        newpasswordError =
        'Min 6 chars with uppercase,\nlowercase, number & special char';
      }

      if (reenterPassword.isEmpty) {
        reenterpasswordError = 'Re-enter password';
      } else if (newPassword != reenterPassword) {
        reenterpasswordError = 'Passwords do not match';
      }
    });

    if (newpasswordError.isEmpty && reenterpasswordError.isEmpty) {
      handleAdd();
    }
  }
  void passwordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Error!'),
          content: Text(
            'You are already using this password. Please choose a different one.',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: [
            TextButton(
              child: Text('Cancel' ,
                style: TextStyle(
                  color: Colors.red ,
                  fontSize: 15,// Customize Ok button text color
                ),),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Ok' ,style: TextStyle(
                color: Colors.black ,
                fontSize: 15,// Customize Ok button text color
              ),),
              onPressed: () => Navigator.of(context).pop(),

            ),
          ],
        );
      },
    );
  }
  bool buttondisable = false;
  Future<void> handleAdd() async {
    if (password == reenterpasswordController.text.trim()) {
      passwordDialog(); // show alert
      return; // prevent proceeding to try block
    }
    setState(() {
      buttondisable = true;
    });

    try {
      final response = await PasswordService.changepassword(cardCode!, newpasswordController.text, {});

      if (response.statusCode == 200) {
        print('Password changed successfully!');

        // Show success alert
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Success!'),
            content: Text('Password updated successfully!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => LoginApp()),
                  );
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
      } else {
        print('Failed to update password. Status Code: ${response.statusCode}');

        // Show failure alert
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Error'),
            content: Text('Failed to update password. Try again!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // Close alert
                child: Text('OK'),
              ),
            ],
          ),
        );
      }
    }
    catch (error) {
      print('Error occurred: $error');

      // Show error alert
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Error'),
          content: Text('Something went wrong. Please try again later.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Close alert
              child: Text('OK'),
            ),
          ],
        ),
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
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProfileTab(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar:
        AppBar(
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
                  builder: (context) => ProfileTab(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );// Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        // drawer: DrawerScreen(),
        backgroundColor: Color(0xFFFFFFFF),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 25,
            horizontal: 20,
          ),
          children: [
            SizedBox(
              height: 15,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'New Password',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),

                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), /// Change cursor color to green
                  )
              ),
              child: SizedBox(
                height: 75.0, // Adjust the height of TextField
                child: Column( // Use a column to have multiple children
                  children: [
                    TextField(
                      controller: newpasswordController,
                      obscureText: !newPasswordVisible, // Control text visibility
                      onChanged: (value) {
                        setState(() {
                          newpassword=value;
                          newpasswordError = '';
                        });
                      },
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            newPasswordVisible
                                ? Icons.visibility // Show visible icon
                                : Icons.visibility_off_outlined,
                            size: 20,// Show hidden icon
                            color: Color(0xffB40028),
                          ),
                          onPressed: () {
                            setState(() {
                              newPasswordVisible = !newPasswordVisible; // Toggle visibility
                            });
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 10), // Add left margin
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          newpasswordError, // Display error message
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
            SizedBox(height: 20,),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Re - Enter Password ',// Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),

                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), /// Change cursor color to green
                  )
              ),
              child: SizedBox(
                height: 75.0, // Adjust the height of TextField
                child: Column( // Use a column to have multiple children
                  children: [
                    TextField(
                      controller: reenterpasswordController,
                      obscureText: !reenterPasswordVisible, // Control text visibility
                      onChanged: (value) {
                        setState(() {
                          reenterpassword=value;
                          reenterpasswordError = '';
                        });
                      },
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0), // Adjust border radius here
                        ),
                        fillColor: Color(0xffE1E2E3), // Gray fill color
                        filled: true,
                        suffixIcon: IconButton(
                          icon: Icon(
                            reenterPasswordVisible
                                ? Icons.visibility // Show visible icon
                                : Icons.visibility_off_outlined,
                            size: 20,// Show hidden icon
                            color: Color(0xffB40028),
                          ),
                          onPressed: () {
                            setState(() {
                              reenterPasswordVisible = !reenterPasswordVisible; // Toggle visibility
                            });
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 10), // Add left margin
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          reenterpasswordError, // Display error message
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


            SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Update'),
                onPressed: buttondisable ? null : handleSubmit, // Disable button if buttondisable is true
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttondisable ? Colors.grey : Color(0xffB40028),
                  foregroundColor: Colors.white,
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight:FontWeight.normal ,
                    fontFamily: 'Poppins',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

