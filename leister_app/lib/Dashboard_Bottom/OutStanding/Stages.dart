import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leister_app/DBServices/TotalOutstandingAllService.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class Stages extends StatefulWidget {
  final String OutstandingId;
  final String customername;
  final String contactPerson;
  final String product;
  final String application;
  final String source1;
  final String source2;
  final String salesOpportunitystartdate;
  final String salesOpportunityremark;
  final String opportunityId;

  const Stages({Key? key,
    required this.OutstandingId,
    required this.customername,
    required this.contactPerson,
    required this.product,
    required this.application,
    required this.source1,
    required this.source2,
    required this.salesOpportunitystartdate,
    required this.salesOpportunityremark,
    required this.opportunityId,
  }) : super(key: key);

  @override
  _StagesState createState() => _StagesState();
}

class _StagesState extends State<Stages> {
  void showAddEventModal(BuildContext context) {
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
                            color: Color(0xffB40028),
                            onPressed: () {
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
                            icon: FaIcon(FontAwesomeIcons.shoppingCart,
                              size: 20,
                              color:Color(0xffB40028),
                            ),
                            onPressed: (){},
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
  late String cardCode;
  late String cardName;
  late String opportunityId;
  String? sessionId;
  String responseMessage = "";
  @override
  void initState() {
    super.initState();
    cardCode=widget.OutstandingId;
    cardName=widget.customername;
    opportunityId=widget.opportunityId;
    fetchUserFlutter(opportunityId);
  }

  List<Map<String, dynamic>>  SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  bool _isLoading = false;
  Future<void> fetchUserFlutter(cardCode) async {

    setState(() {
      _isLoading = true;
    });
    try {
      final response = await TotalOutstandingAllService.selectStagesByOpprId(cardCode);
      print('Response: $response');

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        print('sales opportunity reportretrieved successfully: $responseBody');

        setState(() {
          SalesOpportunitiesData = responseBody.cast<Map<String, dynamic>>();
          SalesOpportunitiesData.sort((a, b) {
            int numA = int.tryParse(a['stageKey'].toString()) ?? 0;
            int numB = int.tryParse(b['stageKey'].toString()) ?? 0;
            return numB.compareTo(numA); // Descending order
          });

          _filteredReports = SalesOpportunitiesData;
        });
      } else {
        print('Failed to retrieve inspection reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving inspection reports: $error');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body: Column(
        children: [
          SizedBox(height: 12,),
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
                onPressed: () {
                },
                child:
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Expanded( // Ensure text expands to occupy the row space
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
          SizedBox(height: 20,),
          _filteredReports.isEmpty && !_isLoading
              ? Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 150.0), // Add margin at the top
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
              : _isLoading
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
              itemCount: _filteredReports.length,  // Ensure `value` exists
              itemBuilder: (context, index) {
                var item = _filteredReports[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
                print('-------filtered data sta---$_filteredReports');

                var stages = (item['stages']?.toString() ?? 'null');
                var stageStatus = (item['stageStatus']?.toString() ?? 'null');
                var startDate = (item['stagesStartDate']?.toString() ?? 'null');
                if (startDate != 'null') {
                  try {
                    DateTime parsedDate = DateTime.parse(startDate);
                    startDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                  } catch (e) {
                    print('Error formatting date: $e');
                  }
                }
                var stageSalesPersonName = (item['stageSalesPersonName']?.toString() ?? 'null');
                var endDate = (item['stagesClosingDate']?.toString() ?? 'null');
                if (endDate != 'null') {
                  try {
                    DateTime parsedDate = DateTime.parse(endDate);
                    endDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                  } catch (e) {
                    print('Error formatting date: $e');
                  }
                }
                return  Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                  child:
                  Card(
                    child: Container(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,                    elevation: 0,
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {
                          // Handle button press if needed
                        },
                        child:
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 10,),
                            Padding(
                              padding: const EdgeInsets.only(left: 23.0,),
                              child:
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stages,
                                              style: TextStyle(
                                                color:Color(0xffB40028),
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stageStatus,
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Heading
                            SizedBox(height: 10,),
                            Column(
                              children: [
                                Divider(
                                  color: Color(0xffE7E9EE),
                                  thickness: 2,
                                  height: 0,
                                ),
                              ],
                            ),
                            SizedBox(height: 10,),
                            Padding(
                              padding: const EdgeInsets.only(left: 23.0,),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              startDate,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Start Date",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stageSalesPersonName,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Sales Person",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),


                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              endDate,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Closing Date",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "",
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "",
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 15,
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
                            SizedBox(height: 10,)
                          ],
                        ),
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

