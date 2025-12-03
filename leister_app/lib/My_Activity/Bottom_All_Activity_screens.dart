import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/My_Activity/All_Activity.dart';
import 'package:leister_app/My_Activity/My_Activity.dart';
import 'package:leister_app/My_Activity/Upcoming_Activity.dart';

class DailyActivity extends StatefulWidget {
  @override
  _DailyActivityState createState() => _DailyActivityState();
}

class _DailyActivityState extends State<DailyActivity> {
  int _currentIndex = 0;

  final Color activeColor = Color(0xFFB40028); // Active color for icons

  // Ensure screens match navigation order
  final List<Widget> _screens = [
    DailyActivityScreen(), // My Activity -> Index 0
    UpcomingActivityScreen(), // Upcoming Activity -> Index 1
    AllActivity(), // All Activity -> Index 2
  ];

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
          return false; // Prevent the default back button action (i.e., pop the current screen)
        },
    child: Scaffold(
    appBar: AppBar(
        backgroundColor: activeColor,
        title: Text(
          _getTitle(),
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
                builder: (context) => DashboardScreen(
                  // OutstandingId: cardCode,
                  // customername: cardName,
                ),
              ),
            );
          },
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Update screen on tap
          });
        },
        color: activeColor,
        backgroundColor: Color(0xffF0F1F5),
        items: [
          CurvedNavigationBarItem(
            child: Icon(Icons.access_alarm_outlined, color: Colors.white),
            label: 'Daily Visit Reports',
            labelStyle: TextStyle(color: Colors.white),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.task, color: Colors.white),
            label: 'Upcoming Activity',
            labelStyle: TextStyle(color: Colors.white),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.date_range, color: Colors.white),
            label: 'All Activity',
            labelStyle: TextStyle(color: Colors.white),
          ),
        ],
      ),
    ));
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Daily Visit Reports';
      case 1:
        return 'Upcoming Activity';
      case 2:
        return 'All Activity';
      default:
        return '';
    }
  }
}

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DailyActivity(),
  ));
}
