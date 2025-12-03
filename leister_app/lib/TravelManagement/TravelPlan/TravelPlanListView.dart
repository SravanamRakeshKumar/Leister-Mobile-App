import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/TravelManagement/TravelManagementListView.dart';
import 'package:leister_app/TravelManagement/TravelPlan/HostelBookingTabbar.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TicketBookingTabbar.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravelPlanTabbar.dart';


class TravelPlanListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => TravelManagementListView()),
                (Route<dynamic> route) => false, // Removes all previous routes
          );
          return false; // Prevent the default back button action (i.e., pop the current screen)
        },
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: DefaultTabController(
            length: 3, // Number of tabs: Price and Stock
            child: Scaffold(
              appBar:
              AppBar(
                backgroundColor: const Color(0xffB40028),
                title: const Text(
                  'Travel Plan',
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                    fontFamily: 'Poppins',

                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: Colors.white,
                  onPressed: () {
                    Navigator.of(context).pop(); // Close current screen
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => TravelManagementListView()),
                          (Route<dynamic> route) => false,
                    ); // Navigate to LoginView and remove previous routes
                  },
                ),
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(50.0), // Adjust the height as needed
                  child: Container(
                      color: Colors.white, // Set background color to white
                      child: const
                      TabBar(
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(color: Color(0xffB40028),  width: 2.0), // Blue color with custom thickness
                        ),
                        labelColor: Colors.black, // Color of the selected tab text
                        // unselectedLabelColor: Colors.black,  // Color of the unselected tab text
                        tabs: [
                          Tab(
                            child: Text(
                              'Travel Plan',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Tab(
                            child: Text(
                              'Ticket Booking',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Tab(
                            child: Text(
                              'Hostel Booking',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      )
                  ),
                ),
              ),
              backgroundColor: const Color(0xffF0F1F5),
              body:  TabBarView(
                children: [
                  TravelPlanTabbar(),
                  TicketBookingTabbar(),
                  HostelBookingTabbar(),// For Stock tab content

                ],
              ),
            ),
          ),
        ));
  }
}


