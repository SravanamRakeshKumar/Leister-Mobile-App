import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityLeadBP/ActivityLeadBPActivityTab.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityLeadBP/ActivityLeadBPAddActivity.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityLeadBP/ActivityLeadBPAddSalesOpportunity.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityLeadBP/ActivityLeadBPSalesOpportunitiesTab.dart';
import 'package:leister_app/Dashboard_Bottom/Activity/ActivityTabbar/ActivityTabbar.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesOpportunityLeadBPActivity.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesOpportunityLeadBPActivityTab.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesOpportunityLeadBPAddSalesOpportunity.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLead%20BP/SalesOpportunityLeadBpSalesOpportunitiesTab.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLeads.dart';

class ActivityLeadBPTab extends StatelessWidget {
  final String OutstandingId;
  final String customername;
  const ActivityLeadBPTab({Key? key,
    required this.OutstandingId,
    required this.customername,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ActivityTabbar(
              // OutstandingId: OutstandingId,
              // customername: customername,
            ),
          ),
        );
        return false; // Prevent the default back button action (i.e., pop the current screen)
      },
      child: DefaultTabController(
          length: 2, // Number of tabs: Activity and Sales Opportunity
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xffB40028),
              title: const Text(
                'Business Partner Details',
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
                      builder: (context) => ActivityTabbar(
                        // OutstandingId: cardCode,
                        // customername: cardName,
                      ),
                    ),
                  );
                },
              ),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(50.0), // Adjust the height as needed
                child: Container(
                  color: Colors.white, // Set background color to white
                  child: const TabBar(
                    indicator: UnderlineTabIndicator(
                      borderSide: BorderSide(color: Color(0xffB40028), width: 2.0), // Red color with custom thickness
                    ),
                    labelColor: Colors.black, // Color of the selected tab text
                    tabs: [
                      Tab(
                        child: Text(
                          'Activity',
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
                  ),
                ),
              ),
            ),
            backgroundColor: const Color(0xffF0F1F5),
            body: TabBarView(
              children: [
                ActivityLeadBPActivityTab(OutstandingId: OutstandingId,cutomername:customername),
                ActivityLeadBpSalesOpportunitiesTab(OutstandingId: OutstandingId,cutomername:customername),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                showAddEventModal(context, OutstandingId,customername);
              },
              backgroundColor: const Color(0xffB40028), // Red color
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ),

    );
  }
}
void showAddEventModal(BuildContext context, String outstandingId,String customername) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Ensures full width and height options
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(30),
      ),
    ),
    builder: (BuildContext context) {
      return Container(
        width: MediaQuery
            .of(context)
            .size
            .width, // Full width of the screen
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Any Action',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xffB40028),
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 10),
            Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                child:
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround, // Spread the columns evenly in the row
                  crossAxisAlignment: CrossAxisAlignment.center, // Center the row items vertically
                  children: [
                    // First Action
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center, // Align icon and text in the center of the column
                      crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                      children: [
                        IconButton(
                          icon: const Icon(Icons.file_copy_rounded,size: 30),
                          color:Color(0xffB40028),
                          onPressed: () {
                            // Navigator.pushAndRemoveUntil(
                            //   context,
                            //   MaterialPageRoute(builder: (context) => ActivityLeadBPAddActivity(OutstandingId: outstandingId,customername:customername)),
                            //       (Route<dynamic> route) => false,
                            // );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>ActivityLeadBPAddActivity(OutstandingId: outstandingId,customername:customername)
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 5), // Add spacing between the icon and text
                        Text(
                          'Activity',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center, // Ensure text is aligned to the center
                        ),
                      ],
                    ),
                    // Second Action
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center, // Align icon and text in the center of the column
                      crossAxisAlignment: CrossAxisAlignment.center, // Center-align the content horizontally in the column
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_shopping_cart,size: 30),

                          color:Color(0xffB40028),
                          onPressed: () {
                            // Navigator.pushAndRemoveUntil(
                            //   context,
                            //   MaterialPageRoute(builder: (context) => ActivityLeadBPAddSalesOpportunity(OutstandingId: outstandingId,customername:customername)),
                            //       (Route<dynamic> route) => false,
                            // );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ActivityLeadBPAddSalesOpportunity(OutstandingId: outstandingId,customername:customername)
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 5), // Add spacing between the icon and text
                        Text(
                          'Sales Opportunity',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center, // Ensure text is aligned to the center
                        ),
                      ],
                    ),
                  ],
                )
            ),
            SizedBox(height: 20),
          ],
        ),

      );
    },
  );
}
