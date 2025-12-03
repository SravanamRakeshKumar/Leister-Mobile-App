import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Profile/Change_password.dart';
import 'package:leister_app/Profile/Profile.dart';

class ProfileTab extends StatelessWidget {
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
      child: DefaultTabController(
        length: 2, // Number of tabs: Activity and Sales Opportunity
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xffB40028),
            title: const Text(
              'Profile',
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
                    builder: (context) => DashboardScreen(
                      // OutstandingId: item['CardCode'] ?? "null",
                      // customername: item['CardName'] ?? "null",
                    ),
                  ),
                );
              },
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(50.0),
              child: Container(
                color: Colors.white,
                child: const TabBar(
                  // ❌ Remove isScrollable
                  // isScrollable: true,

                  // 👇 Optional: make tabs take full width equally
                  indicator: UnderlineTabIndicator(
                    borderSide: BorderSide(color: Color(0xffB40028), width: 2.0),
                  ),
                  labelColor: Colors.black,
                  tabs: [
                    Tab(
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'Change Password',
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
              Profile(),
              ChangePassword(),
            ],
            // ),
          ),
        ),
      ),
    );
  }
}
      // child: DefaultTabController(
      //   length: 2,
      //   child: Scaffold(
      //     appBar: AppBar(
      //       backgroundColor: const Color(0xffB40028),
      //       title: const Text(
      //         'Profile',
      //         style: TextStyle(
      //           fontSize: 22,
      //           color: Colors.white,
      //           fontFamily: 'Poppins',
      //         ),
      //       ),
      //       leading: IconButton(
      //         icon: const Icon(Icons.arrow_back),
      //         color: Colors.white,
      //         onPressed: () {
      //           Navigator.of(context).push(
      //             MaterialPageRoute(
      //               builder: (context) => DashboardScreen(
      //                 // OutstandingId: cardCode,
      //                 // customername: cardName,
      //               ),
      //             ),
      //           );
      //         },
      //       ),
      //       bottom: PreferredSize(
      //         preferredSize: Size.fromHeight(50.0),
      //         child: Container(
      //           color: Colors.white,
      //           child: const TabBar(
      //             indicator: UnderlineTabIndicator(
      //               borderSide: BorderSide(color: Color(0xffB40028), width: 2.0),
      //             ),
      //             labelColor: Colors.black,
      //             tabs: [
      //               Tab(
      //                 child: Text(
      //                   'Profile',
      //                   style: TextStyle(
      //                     fontSize: 18,
      //                     fontFamily: 'Poppins',
      //                     color: Colors.black,
      //                   ),
      //                 ),
      //               ),
      //               Tab(
      //                 child: Text(
      //                   'Change Password',
      //                   style: TextStyle(
      //                     fontSize: 18,
      //                     fontFamily: 'Poppins',
      //                     color: Colors.black,
      //                   ),
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ),
      //       ),
      //     ),
      //     backgroundColor: const Color(0xffF0F1F5),
      //     body: TabBarView(
      //       children: [
      //         Profile(),
      //         ChangePassword(),
      //       ],
      //     ),
      //   ),
      // ),


