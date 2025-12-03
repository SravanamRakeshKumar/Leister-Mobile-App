import 'package:flutter/material.dart';
import 'package:leister_app/HRMS/HRMSListView.dart';
import 'package:leister_app/TravelManagement/TravelManagementListView.dart';
import 'package:leister_app/TravelManagement/TravelPlan/AddTravelPlan.dart';

class TravelPlanTabbar extends StatefulWidget {
  final Map<String, dynamic>? data;
  TravelPlanTabbar({this.data});

  @override
  State<TravelPlanTabbar> createState() => _TravelPlanTabbarState();
}
class _TravelPlanTabbarState extends State<TravelPlanTabbar> {
  List<Map<String, dynamic>>  TickgetBookingData = [];
  List<Map<String, dynamic>> _filteredReportsTickgetBookingData = [];
  TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredReportsTickgetBookingData = TickgetBookingData;
      });
      return;
    }
    setState(() {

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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) =>TravelManagementListView()),
        );
        return false;
      },
      child:  Scaffold(
        backgroundColor: Color(0xffF0F1F5),
        body:ListView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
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
                    hintText: 'Search Travel Id',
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
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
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

                    },

                    child:
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 3,),
                        Padding(
                          padding: const EdgeInsets.only(left: 23.0,),
                          child:
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(child:
                              Container(
                                // margin: const EdgeInsets.fromLTRB(23.0,0, 0,0),
                                child: Text(  "Travel101",
                                  style: TextStyle(color: Color(0xffB40028), fontSize: 16, fontWeight: FontWeight.bold,),
                                ),
                              ),
                              ),
                              Container(
                                margin: const EdgeInsets.fromLTRB(0.0,0, 0,0),
                                child:
                                IconButton(icon: Icon(Icons.delete, size: 20.0,),color:Color(0xffB40028),
                                  onPressed: () {
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Divider(color: Color(0xffE7E9EE), thickness: 2,height: 0, ),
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
                                          "1234",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Travel Type",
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
                                          "28-04-2025",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Travel Date",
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
                                          "28-04-2025",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Arrival Date",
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
                                          "Active",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Booking Status",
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
                                          "Chennai",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Location",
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
                                          "On",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Travel Mode",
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
                                          "28-04-2025",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          "Applied On",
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
                                          "Active",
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
            ),

          ],
        ),
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom == 0
            ? FloatingActionButton(
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddTravelPlan(),
              ),
            );
          },
          child: Icon(
            Icons.add,
            color: Colors.white,
          ),
          backgroundColor: Color(0xffB40028),
        )
            : null,
      ),
    );
  }
}

