import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'BusinessPartnerActivityTabbar.dart';
import 'SalesOpportunityActivityTabbar.dart';

class ActivityTabbar extends StatelessWidget {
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
        child: DefaultTabController(
            length: 2, // Number of tabs: Price and Stock
            child: Scaffold(
              appBar:
              AppBar(
                backgroundColor: const Color(0xffB40028),
                title: const Text(
                  'Lead Activities',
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
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => DashboardScreen(
                          // OutstandingId: cardCode,
                          // customername: cardName,
                        ),
                      ),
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
                              'Business Partner',
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Poppins',
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Tab(
                            child: Text(
                              'Sales Opportunity',
                              style: TextStyle(
                                fontSize: 18,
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
                  BusinessPartnerActivityTabbar(),
                  SalesOpportunityActivityTabbar(),// For Stock tab content
                ],
              ),
            ),

        ));
  }
}


