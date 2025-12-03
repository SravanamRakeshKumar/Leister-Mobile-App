import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class SalesOpportunityLeadBPStagesTab extends StatefulWidget {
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
  const SalesOpportunityLeadBPStagesTab({Key? key,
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
  _SalesOpportunityLeadBPStagesTabState createState() => _SalesOpportunityLeadBPStagesTabState();
}

class _SalesOpportunityLeadBPStagesTabState extends State<SalesOpportunityLeadBPStagesTab> {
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
  Future<void> fetchUserFlutter(opprId) async {

    setState(() {
      _isLoading = true;
    });
    try {
      final response = await BusinessPartnerAllService.selectStagesByOpprId(opprId);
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

