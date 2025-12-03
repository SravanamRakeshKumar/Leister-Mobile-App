import 'package:flutter/material.dart';
import 'package:leister_app/BusinessPartner/BusinessPartner.dart';
import 'package:leister_app/DBServices/ServiceLayerService/BPIWAPService.dart';
import 'package:leister_app/Dashboard.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
class BPIWAP extends StatefulWidget {

  final String code;

  const BPIWAP({Key? key,

    required this.code,


  })
      : super(key: key);
  @override
  _BPIWAPState createState() => _BPIWAPState();
}
class _BPIWAPState extends State<BPIWAP> {
  String cardCode = '';


  @override
  void initState() {
    super.initState();
    cardCode=widget.code;
    selectData(cardCode);
  }




  final String SalesOpportunitiesId = "";
  bool isLoading = true;
  List<Map<String, dynamic>> BpIWAPData = [];
  List<Map<String, dynamic>> filteredBpIWAPData = [];

  Future<void> selectData(cardCode) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await BPIWAPService.selectBpIWAP(cardCode);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody.containsKey('value') && responseBody['value'] is List) {
          setState(() {
            BpIWAPData = (responseBody['value'] as List)
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            filteredBpIWAPData = BpIWAPData;
          });
        } else {
          print('Response does not contain a valid list under "value"');
        }
      } else {
        print('Failed to retrieve products: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving products: $error');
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
        filteredBpIWAPData = BpIWAPData;
      });
      return;
    }
    setState(() {
      filteredBpIWAPData = BpIWAPData.where((report) {
        return (report['Customer Name'] as String).toLowerCase().contains(
            query.toLowerCase());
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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => BusinessPartner()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: const Text(
            'IWAP',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BusinessPartner(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
        // backgroundColor: Color(0xffF0F1F5),
        backgroundColor: Color(0xffF0F1F5),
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
                        hintText: 'Search Code',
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

            SizedBox(height: 20,),
            filteredBpIWAPData.isEmpty && !isLoading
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
                itemCount: filteredBpIWAPData.length,  // Ensure `value` exists
                itemBuilder: (context, index) {
                  print('----${filteredBpIWAPData}');
                  var item = filteredBpIWAPData[index];
                  var applicationLeavel1 = item["'Application Level 1'"]?.toString() ?? "null";
                  var applicationLeavel2 = item["'Application Level 2'"]?.toString() ?? "null";
                  var applicationLeavel3 = item["'Application Level 3'"]?.toString() ?? "null"; // if present
                  var Category = item["'Customer Category'"]?.toString() ?? "null";
                  var Code = item["'CardCode'"] ?? "null";
                  var Name = item["'Customer Name'"]?.toString() ?? "null";
                  var Potential = item["'Growth Potential'"]?.toString() ?? "null";
                  var indsleavel1 = item["'Industry Level 1'"]?.toString() ?? 'null';
                  var indsleavel2 = item["'Industry Level 2'"]?.toString() ?? 'null';
                  var indsleavel3 = item["'Industry Level 3'"]?.toString() ?? 'null';

                  var product = item["'Product'"]?.toString() ?? 'null';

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
                                    text:Name,// Default style applied here
                                    style: TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                    children: [
                                      TextSpan(
                                        text: ' ($Code)', // Different style for the asterisk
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Contact Person
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                applicationLeavel1,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Application Leavel 1",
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
                                                applicationLeavel3,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Application Leavel 3",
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
                                                Potential ,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Potential",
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
                                                indsleavel1,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Industry Level 1",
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
                                                indsleavel3,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Industry Level 3",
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 1),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                applicationLeavel2,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Application Leavel 2",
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
                                                Category,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Category",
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
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                indsleavel2,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Industry Level 2",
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
                                          // Call Icon
                                          // Column(
                                          //   crossAxisAlignment: CrossAxisAlignment.end,
                                          //   children: [
                                          //     IconButton(
                                          //       icon: Icon(Icons.add_call, size: 35, color: Colors.green),
                                          //       onPressed: _showContactDialog,
                                          //     ),
                                          //   ],
                                          // ),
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
  }}
