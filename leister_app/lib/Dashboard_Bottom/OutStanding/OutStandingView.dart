import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard_Bottom/OutStanding/InvoiceTab.dart';
import 'ActivityTab.dart';
import 'AddActivity.dart';
import 'AddSalesOpportunity.dart';
import 'OutStanding.dart';
import 'SalesOpportunitiesTab.dart';

class OutStandingView extends StatelessWidget {
  final String OutstandingId;
  final String customername;
  const OutStandingView({Key? key,
    required this.OutstandingId,
    required this.customername,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OutStanding(
              // OutstandingId: item['CardCode'] ?? "null",
              // customername: item['CardName'] ?? "null",
            ),
          ),
        );
        return false; // Prevent the default back button action
      },
      child: DefaultTabController(
        length: 5, // Number of tabs: Activity and Sales Opportunity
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OutStanding(
                      // OutstandingId: item['CardCode'] ?? "null",
                      // customername: item['CardName'] ?? "null",
                    ),
                  ),
                );
              },
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(50.0), // Adjust the height as needed
              child: Container(
                color: Colors.white, // Set background color to white
                child: const
                // TabBar(
                //   indicator: UnderlineTabIndicator(
                //     borderSide: BorderSide(color: Color(0xffB40028), width: 2.0), // Red color with custom thickness
                //   ),
                //   labelColor: Colors.black, // Color of the selected tab text
                //   tabs: [
                //     Tab(
                //       child: Text(
                //         'Invoice',
                //         style: TextStyle(
                //           fontSize: 15,
                //           fontFamily: 'Poppins',
                //           color: Colors.black,
                //         ),
                //       ),
                //     ),
                //     Tab(
                //       child: Text(
                //         'Activity',
                //         style: TextStyle(
                //           fontSize: 15,
                //           fontFamily: 'Poppins',
                //           color: Colors.black,
                //         ),
                //       ),
                //     ),
                //     Tab(
                //       child: Text(
                //         'Sales Opportunity',
                //         style: TextStyle(
                //           fontSize: 15,
                //           fontFamily: 'Poppins',
                //           color: Colors.black,
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                TabBar(
                  isScrollable: true,  // 👈 add this
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(color: Color(0xffB40028), width: 2.0),
                  ),
                  labelColor: Colors.black,
                  tabs: const [
                    Tab(
                      child: Text(
                        'Invoice',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'Activity',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'Sales Opportunity',
                        style: TextStyle(
                          fontSize: 15,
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
              InvoiceTab(OutstandingId: OutstandingId,cutomername:customername),
              ActivityTab(OutstandingId: OutstandingId,cutomername:customername),
              SalesOpportunitiesTab(OutstandingId: OutstandingId,cutomername:customername),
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AddActivity(OutstandingId: outstandingId,customername:customername)),
                                  // (Route<dynamic> route) => false,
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => Addsalesopportunity(OutstandingId: outstandingId,customername:customername)),
                                  // (Route<dynamic> route) => false,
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
