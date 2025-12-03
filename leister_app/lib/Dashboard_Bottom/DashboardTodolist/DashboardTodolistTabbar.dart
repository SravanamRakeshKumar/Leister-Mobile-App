import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardTodolist/ChanceofSuccess.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardTodolist/DashboardTodolist.dart';


class DashboardtodoListTabbar extends StatelessWidget {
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
                'To do List',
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
                      tabs: [
                        Tab(
                          child: Text(
                            'Chance of success %',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Poppins',
                              color: Colors.black,
                              // fontWeight:FontWeight.bold
                            ),
                          ),
                        ),
                        Tab(
                          child: Text(
                            'Accepted Lead Follow-up',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Poppins',
                              color: Colors.black,
                                // fontWeight:FontWeight.bold

                            ),
                          ),
                        ),
                      ],
                    )
                    // TabBar(
                    //   isScrollable: true,  // 👈 add this
                    //   indicator: const UnderlineTabIndicator(
                    //     borderSide: BorderSide(color: Color(0xffB40028), width: 2.0),
                    //   ),
                    //   labelColor: Colors.black,
                    //   tabs: const [
                    //     Tab(
                    //       child: Text(
                    //         'Chance of success(SO)',
                    //         style: TextStyle(
                    //           fontSize: 11,
                    //           fontFamily: 'Poppins',
                    //           color: Colors.black,
                    //         ),
                    //       ),
                    //     ),
                    //     Tab(
                    //       child: Text(
                    //         'Accepted Lead Follow-up',
                    //         style: TextStyle(
                    //           fontSize: 11,
                    //           fontFamily: 'Poppins',
                    //           color: Colors.black,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                ),
              ),
            ),
            backgroundColor: const Color(0xffF0F1F5),
            body:  TabBarView(
              children: [
                ChanceofSuccess(),
                DashboardTodoList(),// For Stock tab content
              ],
            ),
          ),

        ));
  }
}


