import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerInformationStages.dart';
import 'package:leister_app/DBServices/BusinessPartnerAllService.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadBP/DashboardLeadBPInformationStages.dart';


class DashboardLeadBpSalesOpportunitiesTab extends StatefulWidget {
  final String OutstandingId;
  final String cutomername;
  const DashboardLeadBpSalesOpportunitiesTab({Key? key,
    required this.OutstandingId,
    required this.cutomername,})
      : super(key: key);
  @override
  _DashboardLeadBpSalesOpportunitiesTabState createState() => _DashboardLeadBpSalesOpportunitiesTabState();
}

class _DashboardLeadBpSalesOpportunitiesTabState extends State<DashboardLeadBpSalesOpportunitiesTab> {
  bool isLoading = true;
  String? sessionId;
  String responseMessage = "";
  bool _isLoading = false;
  late String cardCode;
  late String cardName;
  @override
  void initState() {
    super.initState();
    cardCode=widget.OutstandingId;
    cardName=widget.cutomername;
    selectData(cardCode);
  }
  List<Map<String, dynamic>>  SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  TextEditingController _searchController = TextEditingController();

  Future<void> selectData(cardCode) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await BusinessPartnerAllService.selectSalesOpportunityByCardCode(cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        setState(() {
          SalesOpportunitiesData = responseBody.cast<Map<String, dynamic>>();
          SalesOpportunitiesData.sort((a, b) {
            int numA = int.tryParse(a['opportunityId'].toString()) ?? 0;
            int numB = int.tryParse(b['opportunityId'].toString()) ?? 0;
            return numB.compareTo(numA); // Descending order
          });
          _filteredReports = SalesOpportunitiesData;
        });
      } else {
        print('Failed to retrieve BP reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving BP reports: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReports = SalesOpportunitiesData;
      });
      return;
    }
    setState(() {

      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredReports = SalesOpportunitiesData.where((report) {
        final searchQuery = normalize(query);

        final contactPersonName = normalize(report['contactPersonName']?.toString() ?? '');
        final statusFF = normalize(report['statusFF']?.toString() ?? '');

        return contactPersonName.contains(searchQuery)||statusFF.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body: Column(
        children: [
          SizedBox(height: 10,),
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
                  hintText: 'Search Contact Person or Stages',
                  hintStyle: TextStyle(
                    color: Color(0xFF686E72),
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Poppins',
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: Icon(Icons.cancel,color: Color(0xffB40028)),
                    onPressed: clearSearch, // Clear the text field when clicked
                  )
                      : Icon(Icons.search,color: Color(0xffB40028)),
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
          _filteredReports.isEmpty && !isLoading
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
              itemCount: _filteredReports.length,  // Ensure `value` exists
              itemBuilder: (context, index) {
                var item = _filteredReports[index];  // Accessing the 'value' list inside the first element of filteredOutstanding
                var cardcode = (item['cardCode']?.toString() ?? 'null');
                var status = (item['statusFF']?.toString() ?? 'null');
                var startDate = (item['startDate']?.toString() ?? 'null');
                if (startDate != 'null') {
                  try {
                    DateTime parsedDate = DateTime.parse(startDate);
                    startDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                  } catch (e) {
                    print('Error formatting date: $e');
                  }
                }
                var product = (item['product']?.toString() ?? 'null');
                var contactPersonName = (item['contactPersonName']?.toString() ?? 'null');
                var cateogory = (item['category']?.toString() ?? 'null');
                var endDate = (item['endDate']?.toString() ?? 'null');

                if (endDate != 'null') {
                  try {
                    DateTime parsedDate = DateTime.parse(endDate);
                    endDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                  } catch (e) {
                    print('Error formatting date: $e');
                  }
                }
                var salespersonName = (item['salesName']?.toString() ?? 'null');
                var contactperson = (item['contactPerson']?.toString() ?? 'null');
                var application = (item['application']?.toString() ?? 'null');
                var source1 = (item['source1']?.toString() ?? 'null');
                var source2 = (item['source2']?.toString() ?? 'null');
                var salesOpportunitystartdate = (item['startDate']?.toString() ?? 'null');
                var salesOpportunityremark= (item['remarks']?.toString() ?? '');
                var salesOpportunity= (item['salesOpportunity']?.toString() ?? '');
                var industry= (item['industryName']?.toString() ?? '');
                var remarks= (item['remarks']?.toString() ?? '');
                var opportunityId= (item['opportunityId']?.toString() ?? '');
                var PredDateRaw = item['predictedClosingDate']?.toString() ?? '';
                String PredDate = '';
                if (PredDateRaw.isNotEmpty) {
                  try {
                    // Parse the string into DateTime
                    DateTime parsedDate = DateTime.parse(PredDateRaw);
                    // Format into dd-MM-yyyy
                    PredDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                  } catch (e) {
                    PredDate = PredDateRaw; // fallback if parsing fails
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
                          var status = (item['statusFF']?.toString() ?? 'null'); // Get the status value
                          if (status == 'Open') {
                            // Navigator.of(context).pop();
                            // Navigator.pushAndRemoveUntil(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) =>
                            //         DashboardLeadBPInformationStages(
                            //
                            //       // builder: (context) => BusinessPartnerInformationStages(
                            //         OutstandingId: cardcode,
                            //         customername: cardName,
                            //         contactPerson: contactperson,
                            //         product: product,
                            //         application: application,
                            //         source1: source1,
                            //         source2: source2,
                            //         salesOpportunitystartdate: salesOpportunitystartdate,
                            //         salesOpportunityremark: salesOpportunityremark,
                            //         startDate: startDate,
                            //         contactPersonName: contactPersonName,  // Corrected here
                            //         salespersonName: salespersonName,
                            //         endDate:endDate,
                            //         salesOpportunity: salesOpportunity,  // Corrected here
                            //         industry: industry,
                            //         remarks:remarks,
                            //         opportunityId:opportunityId,
                            //         PredDate:PredDate
                            //     ),
                            //   ),
                            //       (Route<dynamic> route) => false,
                            // );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>      DashboardLeadBPInformationStages(

                                  // builder: (context) => BusinessPartnerInformationStages(
                                    OutstandingId: cardcode,
                                    customername: cardName,
                                    contactPerson: contactperson,
                                    product: product,
                                    application: application,
                                    source1: source1,
                                    source2: source2,
                                    salesOpportunitystartdate: salesOpportunitystartdate,
                                    salesOpportunityremark: salesOpportunityremark,
                                    startDate: startDate,
                                    contactPersonName: contactPersonName,  // Corrected here
                                    salespersonName: salespersonName,
                                    endDate:endDate,
                                    salesOpportunity: salesOpportunity,  // Corrected here
                                    industry: industry,
                                    remarks:remarks,
                                    opportunityId:opportunityId,
                                    PredDate:PredDate
                                ),
                              ),
                            );
                          } else {

                          }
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
                                              cardcode,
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
                                              status,
                                              style: TextStyle(
                                                color: status == "Lost" ? Colors.grey : Colors.black, // Conditional color
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )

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
                                  thickness: 2, // Thickness of the divider line
                                  height: 0, // Set height to 0 for precise control
                                ),
                              ],
                            ),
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
                                              contactPersonName,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Contact Person",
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
                                              salespersonName,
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
                                              industry,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Industry",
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
                                              application,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Application",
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
                                              product,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              "Product List",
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
