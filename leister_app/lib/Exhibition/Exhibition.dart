import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Exhibition/ExhibitionDetails.dart';
import 'package:leister_app/DBServices/ExhibitionService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class Exhibition extends StatefulWidget {
  @override
  _ExhibitionState createState() => _ExhibitionState();
}

class _ExhibitionState extends State<Exhibition> {
  List<Map<String, dynamic>> exhibitions = [];
  final String exhibitionId = "";
  List<Map<String, dynamic>>filteredExhibitions = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  String? sessionId;
  String? cardCode;
  String? bline;
  String? region;
  String? salesPersonCode;
  String responseMessage = '';

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    fetchExhibitions(cardCode!);

  }

  Future<void> fetchExhibitions(String cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    try {
      setState(() => isLoading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          Map<String, Map<String, dynamic>> uniqueExpos = {}; // Map to store unique _id
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter":userReportingcode,
            };
            // print('------data-----${data}');
            final response = await ExpoService.selectAllException(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);

              if (responseBody != null && responseBody.isNotEmpty) {
                for (var expo in responseBody) {
                  String expoId = expo['_id']?.toString() ?? '';
                  if (expoId.isNotEmpty) {
                    uniqueExpos[expoId] = expo; // Store only unique _id entries
                  }
                }
              }
            }
          }).toList();
          await Future.wait(apiCalls);
          exhibitions.sort((a, b) {
            DateTime dateA = DateFormat('yyyy-mm-dd').parse(a['startDate']);
            DateTime dateB = DateFormat('yyyy-mm-dd').parse(b['startDate']);
            return dateB.compareTo(dateA); // Descending
          });
          setState(() {
            exhibitions = uniqueExpos.values.toList(); // Convert map values back to list
            filteredExhibitions = List.from(exhibitions);
          });
        }
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        isLoading = false;
      });
      print("Error: $e");
    }
  }


  TextEditingController _searchController = TextEditingController();
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredExhibitions = exhibitions;
      });
      return;
    }
    // setState(() {
    //   filteredExhibitions = exhibitions.where((report) {
    //     return (report['name'] as String).toLowerCase().contains(query.toLowerCase());
    //   }).toList();
    // });
    setState(() {

      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filteredExhibitions = exhibitions.where((report) {
        final searchQuery = normalize(query);

        final contactPersonName = normalize(report['name']?.toString() ?? '');
        final code = normalize(report['code']?.toString() ?? '');

        return contactPersonName.contains(searchQuery)||code.contains(searchQuery);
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
            'Exhibition',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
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
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: TextField(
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
              ),
            ),
            isLoading
                ? Expanded(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xffB40028)),
              ),
            )
                : filteredExhibitions.isEmpty
                ? Expanded(
              child: Center(
                child: Text(
                  'No exhibitions available.',
                  style: TextStyle(
                      fontSize: 16, color: Colors.grey, fontFamily: 'Poppins'),
                ),
              ),
            )
                : Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: filteredExhibitions.length,
                itemBuilder: (context, index) {
                  final expo = filteredExhibitions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Card(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ExhibitionDetails(
                                exhibitionId: expo['_id'],
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(25.0, 10, 0, 0),
                              child: Text(
                                "${expo['name']} (${expo['code']})",
                                style: TextStyle(
                                    color: Color(0xffB40028),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            Divider(
                              color: Color(0xffE7E9EE),
                              thickness: 2,
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 25.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expo['startDate'] ?? 'N/A',
                                        style: TextStyle(color: Colors.black, fontSize: 15),
                                      ),
                                      Text(
                                        'Start Date',
                                        style: TextStyle(color: Colors.grey, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expo['endDate'] ?? 'N/A',
                                        style: TextStyle(color: Colors.black, fontSize: 15),
                                      ),
                                      Text(
                                        'End Date',
                                        style: TextStyle(color: Colors.grey, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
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
  }
}
