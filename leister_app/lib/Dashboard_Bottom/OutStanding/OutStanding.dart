import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/TotalOutstandingAllService.dart';
import 'package:leister_app/DBServices/RoleService.dart';

import 'OutStandingView.dart';
class OutStanding extends StatefulWidget {
  @override
  _OutStandingState createState() => _OutStandingState();
}

class _OutStandingState extends State<OutStanding> {
  String? cardCode;
  String responseMessage = "";
  List<Map<String, dynamic>> Outstanding = [];
  List<Map<String, dynamic>> filteredOutstanding = [];
  bool isLoading = true;
  String? regionCode;
  String? bline;
  String fromdate="";
  String todate="";
  String? selectedUser;
  String? costCenterUser;
  String? salesPersonCodefetchNotifications;

  @override
  void initState() {
    super.initState();
    loadUserData();

  }
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    selectedUser = prefs.getString('selectedUser') ?? '';
    costCenterUser = prefs.getString('costCenterUser') ?? '';
    salesPersonCodefetchNotifications = prefs.getString('salesPersonCodefetchNotifications') ?? '';

    print('-----outsalesPersonCodefetchNotifications----${salesPersonCodefetchNotifications}');
    print('-----selectedcostCenterUser----${costCenterUser}');
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    // if(cardCode==costCenterUser) {
    //   await selectData(costCenterUser!);
    // }
    // else if (changesDropdown == true) {
    //   fetchSigleData();
    // }
    // else {
    //   await selectData(costCenterUser!);
    // }
    if (costCenterUser == "ALL") {
      print("✅ Condition: CostCenterUser = All → calling fetchMultipleCount(All)");
      await selectData();
    }else {
      print("✅ Condition: Default (Not All) → calling fetchSingleCount()");
      await fetchSigleData();
    }
  }

  Future<void> selectData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardCode = prefs.getString('CardCode'); // Get saved CardCode

    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      setState(() => isLoading = true);
      final response = await RoleService.selectRole(cardCode!);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode'];
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter": userReportingcode,
              "slpCode": usercode,
            };
            print('------All data-----${data}');
            final response = await TotalOutstandingAllService.selectAllTotalOutstanding(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          Set<String> uniqueCardCodes = {};
          List<Map<String, dynamic>> uniqueSalesOpportunities = allSalesOpportunities.where((item) {
            final String currentCardCode = item['CardCode']?.toString() ?? '';
            if (!uniqueCardCodes.contains(currentCardCode)) {
              uniqueCardCodes.add(currentCardCode);
              return true;
            }
            return false;
          }).toList();

          setState(() {
            Outstanding.clear();
            Outstanding.addAll(uniqueSalesOpportunities); // Updated to use uniqueSalesOpportunities
            filteredOutstanding = List.from(Outstanding);
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }
  Future<void> fetchSigleData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = {
        "costCenter": costCenterUser,
        "slpCode": selectedUser,
      };
      print('--------SingleData----------------${data}');
      final response = await TotalOutstandingAllService.selectAllTotalOutstanding(data);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);

        // Parse the response body into a list of maps
        List<Map<String, dynamic>> allData = List<Map<String, dynamic>>.from(responseBody);

        // Filter data based on some condition (example: remove duplicates by CardCode)
        List<Map<String, dynamic>> filteredData = [];
        Set<String> seenCardCodes = {};

        for (var item in allData) {
          final String currentCardCode = item['CardCode']?.toString() ?? '';
          if (!seenCardCodes.contains(currentCardCode)) {
            seenCardCodes.add(currentCardCode);
            filteredData.add(item);
          }
        }

        setState(() {
          Outstanding = filteredData;
          filteredOutstanding = List<Map<String, dynamic>>.from(filteredData);
        });
      }

      else {
        print('Failed to retrieve myactivity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving myactivity reports: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  TextEditingController _searchController = TextEditingController();
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredOutstanding = Outstanding;
      });
      return;
    }
    setState(() {
      // filteredOutstanding = Outstanding.where((report) {
      //   return (report['CardName'] as String).toLowerCase().contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filteredOutstanding = Outstanding.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CardName']?.toString() ?? '');
        final ActivityNumber = normalize(report['CardCode']?.toString() ?? '');

        return CustomerCode.contains(searchQuery)||ActivityNumber.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xffB40028),
          title: const Text(
            'Outstanding',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DashboardScreen()),
              );
            },
          ),
        ),
        backgroundColor: const Color(0xffF0F1F5),
        body: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        filterSearchResults(value);
                      },
                      cursorColor: Color(0xffB40028),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 1.0, color: Colors.white),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0, color: Colors.white),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0, color: Colors.white),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Search Code or Name',
                        hintStyle: TextStyle(
                          color: Color(0xFF686E72),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                          onPressed: clearSearch,
                        )
                            : Icon(Icons.search, color: Color(0xffB40028)),
                      ),
                    );
                },
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xffB40028),
                ),
              )
                  : filteredOutstanding.isEmpty
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 100.0),
                  child: Text(
                    'No Data',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),
                itemCount: filteredOutstanding.length,
                itemBuilder: (context, index) {
                  var item = filteredOutstanding[index];
                  var cardCode = item['CardCode']?.toString() ?? "null";
                  var cardName = item['CardName'] ?? "null";
                  var salesperson = item['SalesPersonName']?.toString() ?? "null";
                  var balance = item['Balance'] ?.toString() ?? "null";
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OutStandingView(
                            OutstandingId: item['CardCode'] ?? "null",
                            customername: item['CardName'] ?? "null",
                          ),
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "$cardName ($cardCode)",
                                    style: const TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(color: Color(0xffE7E9EE), thickness: 2, height: 10),

                            // Information Rows
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildInfoColumn([
                                    _buildInfoRow(salesperson, "Sales Person"),
                                  ]),
                                ),
                                Expanded(
                                  child: _buildInfoColumn([
                                    _buildInfoRow(balance, "Outstanding"),
                                  ]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                },
              ),
            ),
          ],
        ),
      ),
    );
  }}
Widget _buildInfoRow(String value, String label) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    ),
  );
}
Widget _buildInfoColumn(List<Widget> children) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );
}
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardScreen()),
//               (route) => false,
//         );
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Color(0xffB40028),
//           title: Text(
//             'Outstanding',
//             style: TextStyle(color: Colors.white, fontSize: 22),
//           ),
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () {
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => DashboardScreen()),
//                     (route) => false,
//               );
//             },
//           ),
//         ),
//         backgroundColor: Color(0xffF0F1F5),
//         body:
//         Column(
//           children: [
//             SizedBox(height: 10,),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
//               child: SizedBox(
//                 child: TextField(
//                   controller: _searchController,
//                   onChanged: (value) {
//                     filterSearchResults(value);
//                   },
//                   cursorColor: Color(0xffB40028),
//                   decoration: InputDecoration(
//                     contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
//                     border: OutlineInputBorder(
//                       borderSide: BorderSide(width: 1.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderSide: BorderSide(width: 2.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderSide: BorderSide(width: 2.0, color: Colors.white),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     filled: true,
//                     fillColor: Colors.white,
//                     hintText: 'Search Name',
//                     hintStyle: TextStyle(
//                       color: Color(0xFF686E72),
//                       fontSize: 14,
//                       fontWeight: FontWeight.normal,
//                       fontFamily: 'Poppins',
//                     ),
//                     suffixIcon: _searchController.text.isNotEmpty
//                         ? IconButton(
//                       icon: Icon(Icons.cancel,color: Color(0xffB40028)),
//                       onPressed: clearSearch, // Clear the text field when clicked
//                     )
//                         : Icon(Icons.search,color: Color(0xffB40028)),
//                   ),
//                 ),
//               ),
//             ),
//             SizedBox(height: 15,),
//             filteredOutstanding.isEmpty && !isLoading
//                 ? Center(
//               child: Padding(
//                 padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
//                 child: Text(
//                   'No Data',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontSize: 20,
//                     color: Colors.black,
//                   ),
//                 ),
//               ),
//             )
//                 : isLoading
//                 ? Padding(
//               padding: EdgeInsets.only(top: 50),
//               child: Center(
//                 child: CircularProgressIndicator(
//                   color: Color(0xffB40028),
//                 ),
//               ),
//             )
//                 : Expanded(
//               child: ListView.builder(
//                 itemCount: filteredOutstanding.length,  // Ensure `value` exists
//                 itemBuilder: (context, index) {
//                   print('----outlen--${filteredOutstanding.length}');
//                   var item = filteredOutstanding[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
//                   var cardCode = item['CardCode']?.toString() ?? "null";
//                   var cardName = item['CardName'] ?? "null";
//                   return  Padding(
//                     padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
//                     child: Card(
//                       child: Container(
//
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.white,                    elevation: 0,
//                             padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                           ),
//                           onPressed: () {
//                             Navigator.of(context).pop(); // Close current screen
//                             Navigator.pushAndRemoveUntil(
//                               context,
//                               MaterialPageRoute(builder: (context) => OutStandingView(  OutstandingId:item['CardCode'] ?? "null",customername:item['CardName'] ?? "null")),
//                                   (Route<dynamic> route) => false,
//                             ); // Navigate to LoginView and remove previous routes
//                           },
//                           child:
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 margin: const EdgeInsets.fromLTRB(25.0,0, 0,0),
//                                 child: Text(
//                                   "$cardName ($cardCode)",
//                                   style: TextStyle(
//                                     color: Color(0xffB40028),
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//
//                                   ),
//                                 ),
//                               ),
//                               Divider(
//                                 color: Color(0xffE7E9EE),
//                                 thickness: 2, // Thickness of the divider line
//                                 height: 10, // Set height to 0 for precise control
//                               ),
//
//                               SizedBox(height: 4,),
//                               Padding(
//                                 padding: const EdgeInsets.only(left: 25.0, right: 16.0),
//                                 child: Row(
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 item['SalesPersonName']?.toString() ?? "null",
//                                                 style: TextStyle(
//                                                   color: Colors.black,
//                                                   fontSize: 15,
//                                                   fontWeight: FontWeight.normal,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 "Sales Person",
//                                                 style: TextStyle(
//                                                   color: Colors.grey,
//                                                   fontSize: 15,
//                                                   fontWeight: FontWeight.normal,
//                                                 ),
//                                               ),
//                                               SizedBox(height: 10,),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 '₹ ${item['Balance']?.toString() ?? "null"}',
//                                                 style: TextStyle(
//                                                   color: Colors.black,
//                                                   fontSize: 15,
//                                                   fontWeight: FontWeight.normal,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 "Outstanding",
//                                                 style: TextStyle(
//                                                   color: Colors.grey,
//                                                   fontSize: 15,
//                                                   fontWeight: FontWeight.normal,
//                                                 ),
//                                               ),
//                                               SizedBox(height: 10,),
//
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//
//                   );
//                 },
//               ),
//             ),
//           ],
//
//         ),
//       ),
//     );
//   }
// }
