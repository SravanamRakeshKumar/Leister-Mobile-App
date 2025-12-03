import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/ExhibitionService.dart';
import 'package:leister_app/Exhibition/Add_Exhibition_Lead_FAB.dart';
import 'package:leister_app/Exhibition/Exhibition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExhibitionDetails extends StatefulWidget {
  final String exhibitionId;
  const ExhibitionDetails({Key? key, required this.exhibitionId}) : super(key: key);

  @override
  _ExhibitionState createState() => _ExhibitionState();
}

class _ExhibitionState extends State<ExhibitionDetails> {
  List<dynamic> exhibitions = [];
  List<dynamic> filteredExhibitions = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = false;
  String responseMessage = '';
  String? sessionId;
  String? cardCode;
  String? bline;
  String? region;
  String? salesPersonCode;

  @override
  void initState() {
    super.initState();
    fetchExhibitions();
    loadUserData();
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    bline = prefs.getString('bline') ?? '';
    region = prefs.getString('region') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    print("UserData => CardCode: $cardCode, BLine: $bline, Region: $region, SalesPerson: $salesPersonCode");
  }

  Future<void> fetchExhibitions() async {
    print("Fetching exhibitions for ID: ${widget.exhibitionId}");
    try {
      setState(() => isLoading = true);
      final response = await ExpoService.getAddExhibition(widget.exhibitionId);
      print("Response Status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Fetched Data: $data");
        setState(() {
          exhibitions = data['exhibitions'] ?? [];
          filteredExhibitions = exhibitions;
          isLoading = false;
        });
      } else {
        print("Failed to fetch exhibitions. Status: ${response.statusCode}");
        setState(() {
          isLoading = false;
          responseMessage = "Failed to fetch exhibitions.";
        });
      }
    } catch (e) {
      print("Exception: $e");
      setState(() {
        isLoading = false;
        responseMessage = "Error fetching exhibitions: $e";
      });
    }
  }

  void onSearchChanged(String query) {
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

        final companyName = normalize(report['companyName']?.toString() ?? '');

        return companyName.contains(searchQuery);
      }).toList();
    });
  }
  void clearSearch() {
    searchController.clear();
    onSearchChanged('');
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => Exhibition()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text('Exhibition', style: TextStyle(color: Colors.white, fontSize: 22)),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Exhibition()),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: Column(
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: TextField(
                controller: searchController,
                onChanged: (value) => onSearchChanged(value),
                cursorColor: Color(0xffB40028),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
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
                  hintText: 'Search Name',
                  hintStyle: TextStyle(color: Color(0xFF686E72), fontSize: 14, fontFamily: 'Poppins'),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                    icon: Icon(Icons.cancel, color: Color(0xffB40028)),
                    onPressed: clearSearch,
                  )
                      : Icon(Icons.search, color: Color(0xffB40028)),
                ),
              ),
            ),
            SizedBox(height: 15),
            if (filteredExhibitions.isEmpty && !isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 150.0),
                child: Center(
                  child: Text('No Data', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
                ),
              )
            else if (isLoading)
              Padding(
                padding: EdgeInsets.only(top: 50),
                child: CircularProgressIndicator(color: Color(0xffB40028)),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: filteredExhibitions.length,  // Ensure `value` exists
                  itemBuilder: (context, index) {
                    print('----outlen--${filteredExhibitions.length}');
                    var expo = filteredExhibitions[index];  // Accessing the 'value' list inside the first element of filteredOutstanding

                    return  Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                      child: Card(
                        color:  Colors.white,
                        child: Container(

                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,                    elevation: 0,
                              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: () {},
                            child:
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.fromLTRB(25.0,0, 0,0),
                                  child: Text(
                                    "${(expo['companyName'] != null && expo['companyName'].toString().trim().isNotEmpty) ? expo['companyName'] : 'null'}",
                                    style: TextStyle(
                                      color: Color(0xffB40028),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,

                                    ),
                                  ),
                                ),
                                Divider(
                                  color: Color(0xffE7E9EE),
                                  thickness: 2, // Thickness of the divider line
                                  height: 10, // Set height to 0 for precise control
                                ),

                                SizedBox(height: 4,),
                                Padding(
                                  padding: const EdgeInsets.only(left: 25.0, right: 16.0),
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
                                                  "${(expo['contactPerson'] != null && expo['contactPerson'].toString().trim().isNotEmpty
                                                      ? expo['contactPerson']
                                                      : 'null')} "
                                                      "(${(expo['mobileNo'] != null && expo['mobileNo'].toString().trim().isNotEmpty
                                                      ? expo['mobileNo']
                                                      : 'null')})",
                                                  style: TextStyle(
                                                    color: Color(0xffB40028),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.normal,
                                                  ),
                                                ),
                                                Text(
                                                  "${(expo['city'] != null && expo['city'].toString().trim().isNotEmpty ? expo['city'] : 'null')} "
                                                      "(${(expo['region'] != null && expo['region'].toString().trim().isNotEmpty ? expo['region'] : 'null')})",
                                                  style: TextStyle(  color: Colors.grey,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.normal,
                                                  ),
                                                ),
                                                SizedBox(height: 10,),
                                              ],
                                            ),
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
        floatingActionButton: widget.exhibitionId.isNotEmpty
            ? FloatingActionButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ExhibitionFab(
                  exhibitionId: widget.exhibitionId,
                  scannedText: '',
                ),
              ),
            );
          },
          backgroundColor: Color(0xffB40028),
          child: Icon(Icons.add, color: Colors.white),
        )
            : null,
      ),
    );
  }

}
