import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Profile/profile_tab.dart';

class HRMSListView extends StatefulWidget {
  @override
  _HRMSListViewState createState() => _HRMSListViewState();
}

class _HRMSListViewState extends State<HRMSListView> {
  final Color activeColor = Color(0xFFB40028); // Active color for icons
  final Color cardColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'HRMS',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body:
        ListView(
          children: [
            Padding(
              // padding: const EdgeInsets.all(10),
              padding: EdgeInsets.fromLTRB(5, 0, 5, 10), // Adjust padding as needed

              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 20),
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
                          title: 'Payroll',
                          image: 'assets/attendance.png', // Use correct asset path
                          route: '/PayrollListView',
                        ),
                        _buildGridItem(
                          context,
                          title: 'Travel Management',
                          image: 'assets/leaverequest.png',
                          route: '/TravelManagementListView',
                        ),


                      ],
                    ),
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
        // height: 700, // Set a fixed height or remove it if you want dynamic height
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
                  padding: EdgeInsets.fromLTRB(0, 5, 0, 0), // Adjust padding as needed
                  child: Image.asset(
                    image,
                    width: 55,
                    height: 55,
                  ),
                ),
                SizedBox(height: 5),
                Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, 0), // Adjust padding as needed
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
