import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/HRMS/HRMSListView.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PayrollListView extends StatefulWidget {
  @override
  _PayrollListViewState createState() => _PayrollListViewState();
}

class _PayrollListViewState extends State<PayrollListView> {
  final Color activeColor = Color(0xFFB40028); // Active color for icons
  final Color cardColor = Colors.white;
  String? cardCode;
  String? JobTitle;
  bool isLoading = true; // Add loading state

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    JobTitle = prefs.getString('JobTitle') ?? '';
    print('--------****------${JobTitle}');

    await Future.delayed(Duration(seconds: 2));
    setState(() {
      isLoading = false; // Stop loading after data is loaded
    });
  }

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HRMSListView()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Payroll',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => HRMSListView()),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: isLoading
            ? Container(
          margin: EdgeInsets.only(top: 0),
          child: Align(
            alignment: Alignment.center,  // Align widget to center the CircularProgressIndicator
            child: CircularProgressIndicator(
              color: Color(0xffB40028),
            ),
          ),
        )
// Show loading spinner
            : ListView(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(5, 0, 5, 10), // Adjust padding as needed
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 20),
                    if (JobTitle == "HR") ...[
                      GridView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 18,
                          childAspectRatio: 3 / 2,
                        ),
                        children: [
                          _buildGridItem(
                            context,
                            title: 'Attendance',
                            image: 'assets/attendance.png', // Use correct asset path
                            route: '/Attendance',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Leave Request',
                            image: 'assets/leaverequest.png',
                            route: '/LeaveRequestReport',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Payslip',
                            image: 'assets/payslip.png',
                            route: '/Payslip',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Attendance Report',
                            image: 'assets/attendance.png', // Use correct asset path
                            route: '/AttendanceReport',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Leave Request Approval',
                            image: 'assets/leaverequest.png',
                            route: '/LeaveRequestApproval',
                          ),
                        ],
                      ),
                    ],
                    if (JobTitle != "HR") ...[
                      GridView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 18,
                          childAspectRatio: 3 / 2,
                        ),
                        children: [
                          _buildGridItem(
                            context,
                            title: 'Attendance',
                            image: 'assets/attendance.png', // Use correct asset path
                            route: '/Attendance',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Leave Request',
                            image: 'assets/leaverequest.png',
                            route: '/LeaveRequestReport',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Payslip',
                            image: 'assets/payslip.png',
                            route: '/Payslip',
                          ),
                          _buildGridItem(
                            context,
                            title: 'Attendance Report',
                            image: 'assets/attendance.png', // Use correct asset path
                            route: '/AttendanceReport',
                          ),
                        ],
                      ),
                    ],
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, {required String title, required String image, required String route}) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
        child: Card(
          color: cardColor,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), // Rounded corners
          ),
          child: SizedBox(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(0, 5, 0, 0),
                  child: Image.asset(
                    image,
                    width: 55,
                    height: 55,
                  ),
                ),
                SizedBox(height: 5),
                Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
