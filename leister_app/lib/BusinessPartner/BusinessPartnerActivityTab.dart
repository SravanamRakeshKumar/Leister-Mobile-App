import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BusinessPartnerActivityTab extends StatefulWidget {
  final String OutstandingId;
  final String cutomername;
  const BusinessPartnerActivityTab(
      {Key? key, required this.OutstandingId, required this.cutomername})
      : super(key: key);

  @override
  _BusinessPartnerActivityTabState createState() =>
      _BusinessPartnerActivityTabState();
}

class _BusinessPartnerActivityTabState
    extends State<BusinessPartnerActivityTab> {
  bool isLoading = true;
  String? sessionId;
  String responseMessage = "";
  List<Map<String, dynamic>> ActivityData = [];
  late String cardCode;
  late String cardName;
  String? salesPersonCode;
  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // cardCode = prefs.getString('CardCode') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    print('-------cardCode------${cardCode}');

    // if (role == "Admin" || role == "Lead Management") {
    //   fetchSalesPerson();
    // } else {
    //   fetchUser(cardCode!);
    // }
  }
  @override
  void initState() {
    super.initState();
    cardCode = widget.OutstandingId;
    cardName = widget.cutomername;
    selectData(cardCode);
    loadUserData();
  }

  TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> filtered = [];
  Future<void> selectData(cardCode) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response =
      await BusinessPartnerAllService.selectActivityByCardCode(cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        setState(() {
          ActivityData = responseBody.cast<Map<String, dynamic>>();
          ActivityData.sort((a, b) {
            int numA = int.tryParse(a['activityNumber'].toString()) ?? 0;
            int numB = int.tryParse(b['activityNumber'].toString()) ?? 0;
            return numB.compareTo(numA); // Descending order
          });
          filtered = ActivityData;
        });
      } else {
        print('Failed to retrieve activity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving activity reports: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        filtered = ActivityData;
      });
      return;
    }
    setState(() {
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      filtered = ActivityData.where((report) {
        final searchQuery = normalize(query);

        final contactPersonName =
        normalize(report['contactPersonName']?.toString() ?? '');

        return contactPersonName.contains(searchQuery);
      }).toList();
    });
  }

  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body: Column(
        children: [
          SizedBox(
            height: 10,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: SizedBox(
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
                  hintText: 'Search Contact Person',
                  hintStyle: TextStyle(
                    color: Color(0xFF686E72),
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins',
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                    onPressed:
                    clearSearch, // Clear the text field when clicked
                  )
                      : Icon(Icons.search, color: Color(0xffB40028)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: Container(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 4, // Adjust the elevation value (default is 2.0)
                  padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(
                      color: Color(0xffB40028), // Set the border color
                      width: 2, // Set the border width
                    ),
                  ),
                ),
                onPressed: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      // Ensure text expands to occupy the row space
                      child: Text(
                        "$cardName ($cardCode)",
                        textAlign: TextAlign.center, // Center the text
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Color(0xffB40028),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 20,
          ),
          filtered.isEmpty && !isLoading
              ? Center(
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 150.0), // Add margin at the top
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
              : isLoading
              ? Padding(
            padding: EdgeInsets.only(top: 50),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xffB40028),
              ),
            ),
          )
              : Expanded(
            child: ListView.builder(
              itemCount: filtered.length, // Ensure `value` exists
              itemBuilder: (context, index) {
                var item = filtered[
                index]; // Accessing the 'value' list inside the first element of filteredOutstanding
                var ActivityDate =
                    item['remindOn']?.toString() ?? "null";
                var Activity = item['activityType'] ?? "null";
                // String displayText = item['Activity'].startsWith('cn_')
                //     ? item['Activity'].replaceFirst('cn_', '')  // Remove 'cn_' and display the rest, like 'Meeting'
                //     :item['Activity'];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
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
                      onPressed: () {},
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                margin: const EdgeInsets.fromLTRB(
                                    23.0, 10, 0, 0),
                                child: Text(
                                  "$Activity ($ActivityDate)",
                                  style: TextStyle(
                                    color: Color(0xffB40028),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Divider(
                              color: Color(0xffE7E9EE),
                              thickness: 2,
                              height: 0),
                          SizedBox(height: 10),
                          Padding(
                            padding:
                            const EdgeInsets.only(left: 23.0),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['contactPersonName']
                                                ?.toString() ??
                                                "null",
                                            style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15),
                                          ),
                                          Text("Contact Person",
                                              style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15)),
                                          SizedBox(height: 7),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['salesPerson']
                                                ?.toString() ??
                                                "null",
                                            style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15),
                                          ),
                                          Text("Sales Person",
                                              style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15)),
                                          SizedBox(height: 7),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text.rich(
                                        TextSpan(
                                          text: 'Product: ',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Colors.grey,
                                            fontFamily: 'Poppins',
                                          ),
                                          children: [
                                            TextSpan(
                                              text: item['product'] ??
                                                  "null",
                                              style: TextStyle(
                                                fontSize: 15,
                                                color: Colors.black,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                              ],
                            ),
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
    );
  }
}
