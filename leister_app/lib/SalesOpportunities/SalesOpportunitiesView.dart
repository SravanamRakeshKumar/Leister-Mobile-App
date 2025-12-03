import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunities.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/SalesOpportunityAllService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/ServiceLayerService/SalesopportunityService.dart';

class SalesOpportunitiesView extends StatefulWidget {
 

  @override
  _SalesOpportunitiesViewState createState() => _SalesOpportunitiesViewState();
}

class _SalesOpportunitiesViewState extends State<SalesOpportunitiesView> {
  String? SalesOpportunitiesId;
  String? bline;
  String? salesPersonId;
  String? regionName;
  String endDate='';
  String startDate='';
  String? LoginCode;
  String? fromdate;
  String? todate;
  @override
  void initState() {
    super.initState();
    // cardCode=widget.SalesOpportunitiesId;
    // bline=widget.bline;
    // regionName=widget.regionName;
    // salesPersonId=widget.salesPersonId;
    // LoginCode=widget.LoginCode;


    getSessionId();

  }
  void getSessionId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fromdate = prefs.getString('fromdate') ?? '';
    todate = prefs.getString('todate') ?? '';
    SalesOpportunitiesId = prefs.getString('SalesOpportunitiesId');
    bline = prefs.getString('bline') ?? '';
    regionName = prefs.getString('regionName') ?? '';
    salesPersonId = prefs.getString('salesPersonId');
    LoginCode = prefs.getString('LoginCode') ?? '';
    print('----------LoginCode------${LoginCode}');
    print('----------salesPersonId------${salesPersonId}');
    print('----------SalesOpportunitiesId------${SalesOpportunitiesId}');
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    print(
        '==========category==============${fromdate}${todate}${changesDropdown}');
      fetchContactPerson(SalesOpportunitiesId);
    fetchAllHWC();
  }
  bool _isLoading = false;
  List<Map<String, dynamic>>  SalesOpportunitiesData = [];
  List<Map<String, dynamic>> _filteredReports = [];
  Future<void> fetchAllHWC() async {
    setState(() {
      _isLoading = true;
    });
    try {

      final data = {
        "costCenter": LoginCode,
        "startDate": fromdate,
        "endDate": todate,
        "slpCode": salesPersonId,
      };
      print('---data API Response: ${data}');
      final response = await SalesOpportunityAllService.selectSalesOpportunityHWC(data);
      print('--- API Response: ${response.body}');
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody is List) {
          if (responseBody.isNotEmpty) {
            responseBody = responseBody.first; // Take the first item if it's a list
          } else {
            print('Empty response list');
            return;
          }
        }
        //
        // setState(() {
        //   CardData = [responseBody]; // Ensure it's a list
        //   if (CardData.isNotEmpty) {
        //     horizontalCardData[0]['title'] = responseBody['HotCount'].toString();
        //     horizontalCardData[0]['total'] = responseBody['HotValue'].toString();
        //     horizontalCardData[1]['title'] = responseBody['WarmCount'].toString();
        //     horizontalCardData[1]['total'] = responseBody['WarmValue'].toString();
        //     horizontalCardData[2]['title'] = responseBody['ColdCount'].toString();
        //     horizontalCardData[2]['total'] = responseBody['ColdValue'].toString();
        //   }
        // });
        setState(() {
          CardData = [responseBody]; // Keep list structure
          if (CardData.isNotEmpty) {
            horizontalCardData[0]['title'] = (responseBody['HotCount'] ?? 0).toString();
            horizontalCardData[0]['total'] = (responseBody['HotValue'] ?? 0).toString();
            horizontalCardData[1]['title'] = (responseBody['WarmCount'] ?? 0).toString();
            horizontalCardData[1]['total'] = (responseBody['WarmValue'] ?? 0).toString();
            horizontalCardData[2]['title'] = (responseBody['ColdCount'] ?? 0).toString();
            horizontalCardData[2]['total'] = (responseBody['ColdValue'] ?? 0).toString();
          }
        });

        fetchUserFlutter(SalesOpportunitiesId);

      } else {
        print('Failed to retrieve sales opportunities: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving sales opportunities: $error');
    }
    finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> fetchUserFlutter(cardCode) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await SalesOpportunityAllService.selectByCardCode(cardCode);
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
  TextEditingController _searchController = TextEditingController();

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReports = SalesOpportunitiesData;
      });
      return;
    }
    setState(() {
      // _filteredReports = SalesOpportunitiesData.where((report) {
      //   return (report['cardName'] as String).toLowerCase().contains(query.toLowerCase());
      // }).toList();
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      _filteredReports = SalesOpportunitiesData.where((report) {
        final searchQuery = normalize(query);

        final CustomerCode = normalize(report['CardCode']?.toString() ?? '');
        final CustomerName = normalize(report['cardName']?.toString() ?? '');

        return CustomerCode.contains(searchQuery)||CustomerName.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  final List<Map<String,dynamic>> horizontalCardData = [
    {'title': '', 'image': 'assets/image1.png' ,'season' :'hot','total' :'' },
    {'title': '', 'image': 'assets/image2.png' , 'season':'warm','total' :''},
    {'title': '', 'image': 'assets/image3.png' ,'season':'cold','total' :''},
  ];
  final Color activeColor = Color(0xFFB40028); // Active color for icons
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  List<Map<String,dynamic>> CardData = [

  ];
  Future<void> _makePhoneCall(String number) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: number,
    );
    if (await canLaunch(launchUri.toString())) {
      await launch(launchUri.toString());
    } else {
      throw 'Could not launch $number';
    }
  }


  List<Map<String, dynamic>> ContactPerson = [];
  List<Map<String, dynamic>>filteredContactperson = [];

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Contact Persons',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6, // Limits max height to 60% of screen
            ),
            child: Scrollbar(
              child: ListView.builder(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(), // Smooth scrolling
                itemCount: filteredContactperson.length,
                itemBuilder: (context, index) {
                  final contact = filteredContactperson[index];
                  return ListTile(
                    title: Text(
                      contact['Name'] ?? 'null',
                      style: TextStyle(fontSize: 16),
                    ),
                    subtitle: Text(
                      contact['Cellolar'] ?? 'null', // Handle null values properly
                      style: TextStyle(color: Colors.grey),
                    ),
                    trailing: contact['Cellolar'] != null
                        ? IconButton(
                      icon: Icon(Icons.call, color: Colors.green),
                      onPressed: () => _makePhoneCall(contact['Cellolar']!),
                    )
                        : null, // Hide call button if no phone number
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'Close',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Color _getSeasonColor(String season) {
    switch (season) {
      case 'hot':
        return Color(0xffD40028);
      case 'warm':
        return Color(0xffF8A435);
      case 'cold':
        return Color(0xff73F4EE);
      default:
        return Colors.grey; // Fallback color
    }
  }
  String? sessionId;
  String responseMessage = "";
  List<dynamic> filteredSalesopportunities = [];
  Future<void> fetchContactPerson(cardCode) async {

    try {
      final response = await Salesopportunityservice.selectSalesOpportunityContactPerson(cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);

        if (responseBody.containsKey('value') && responseBody['value'] is List) {
          setState(() {
            ContactPerson = (responseBody['value'] as List)
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            filteredContactperson = ContactPerson;
          });
          // print('------contact Person-------${filteredContactperson}');
        } else {
          print('Response does not contain a valid list under "value"');
        }
      }  else {
        print('Failed to retrieve activity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving activity reports: $error');
    }
  }
  Future<void> saveFilters(String fromDate, String toDate ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromDate', fromDate);
    await prefs.setString('toDate', toDate);
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;

  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SalesOpportunities(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'My Sales Opportunities',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
              onPressed: () async {
                String formattedStartDate = (fromdate != null && fromdate!.isNotEmpty)
                    ? "${DateTime.parse(fromdate!).year.toString().padLeft(4, '0')}-"
                    "${DateTime.parse(fromdate!).month.toString().padLeft(2, '0')}-"
                    "${DateTime.parse(fromdate!).day.toString().padLeft(2, '0')} 00:00:00.000"
                    : "null";

                String formattedEndDate = (todate != null && todate!.isNotEmpty)
                    ? "${DateTime.parse(todate!).year.toString().padLeft(4, '0')}-"
                    "${DateTime.parse(todate!).month.toString().padLeft(2, '0')}-"
                    "${DateTime.parse(todate!).day.toString().padLeft(2, '0')} 00:00:00.000"
                    : "null";
                await saveFilters(formattedStartDate, formattedEndDate);
                Navigator.pushNamed(context, '/SalesOpportunity');
              }
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body:
        Column(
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
                    hintText: 'Search Code or Name',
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
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children:
                    horizontalCardData.map((data) {
                      return Expanded(
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15), // Set the border radius here
                          ),
                          color: cardColor,
                          elevation: 4,
                          child: Container(
                            // color: Colors.white,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(15)),
                                ),
                              ),
                              onPressed: () {},
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(height: 3),
                                  Image.asset(
                                    data['image'],
                                    height: 30, // Adjust height to fit within the card
                                    width: 30,
                                    fit: BoxFit.cover, // Ensure the image fits well
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    data['title'],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.black,fontSize: 10,fontWeight: FontWeight.normal),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    (double.tryParse(data['total']?.toString() ?? '0') ?? 0).toStringAsFixed(2),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.black, fontSize: 12,fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    data['season'], // Display the total
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: _getSeasonColor(data['season']),
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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
                  var item = _filteredReports[index];
                  print('=============${_filteredReports.length}');// Accessing the 'value' list inside the first element of filteredOutstanding
                  var contactPersonName = item['contactPersonName']?.toString() ?? "null";
                  var industryName = item['industryName']?.toString() ?? "null";
                  var application = item['application']?.toString() ?? "null";
                  var salesPerson = item['salesName']?.toString() ?? "null";
                  var cardCode = item['cardCode']?.toString() ?? "null";
                  var cardName = item['cardName']?.toString() ?? "null";
                  var status = item['statusFF']?.toString() ?? "null";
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
                  return  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child: Card(
                      child: Container(

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,                    elevation: 0,
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            // Navigate to LoginView and remove previous routes
                          },
                          child:
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.fromLTRB(25.0,0, 0,0),
                                child:
                                Text.rich(
                                  TextSpan(
                                    text:cardName,// Default style applied here
                                    style: TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                    children: [
                                      TextSpan(
                                        text: ' ($cardCode)', // Different style for the asterisk
                                        style: TextStyle(
                                          color: Color(0xffB40028),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Divider(
                                color: Color(0xffE7E9EE),
                                thickness: 2, // Thickness of the divider line
                                height: 10, // Set height to 0 for precise control
                              ),

                              SizedBox(height: 5,),
                              Padding(
                                padding: const EdgeInsets.only(left: 23.0, right: 16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // First Column
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Contact Person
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

                                          // Industry
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                industryName,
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

                                          // Application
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

                                          // Opportunity Date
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
                                                "Opportunity Date",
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

                                    // Second Column
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 1),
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
                                                "Product",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                          // Sales Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                salesPerson,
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
                                          SizedBox(height: 10),

                                          // Status
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                status,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Status",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),

                                          // Call Icon
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              IconButton(
                                                icon: Icon(Icons.add_call, size: 35, color: Colors.green),
                                                onPressed: _showContactDialog,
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

      ),
    );
  }
}