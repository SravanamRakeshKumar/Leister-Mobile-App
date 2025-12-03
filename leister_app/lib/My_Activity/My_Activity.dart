import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/MyActivityService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/RoleService.dart';

class DailyActivityScreen extends StatefulWidget {
  @override
  _CustomCalendarState createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<DailyActivityScreen> {


  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool isLoading = false;
  String responseMessage = "";
  List<Map<String, dynamic>> itemData = [];

  String? bline, region, salesPersonCode, cardCode;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    loadUserData();
  }

  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bline = prefs.getString('bline') ?? '';
    region = prefs.getString('region') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    cardCode = prefs.getString('CardCode') ?? '';
    fetchTodayActivity(cardCode!);
  }

  Future<void> fetchTodayActivity(String? cardCode) async {
    if (cardCode == null || cardCode.isEmpty) {
      setState(() {
        responseMessage = "User ID is not valid";
        isLoading = false;
      });
      return;
    }
    String formattedDate = getFormattedDate();
    try {
      setState(() => isLoading = true);
      final response = await RoleService.selectRole(cardCode);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];
        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = user['usercode']?.toString() ?? '';
            String userReportingcode = user['userReportingcode']?.toString() ?? '';
            final data = {
              "costCenter": userReportingcode,
              "startDate": formattedDate,
              "endDate": formattedDate,
              "slpCode": usercode
            };
            final response = await MyActivityService.selectToday(data);
            if (response.statusCode == 200) {
              var responseBody = jsonDecode(response.body);
              List<Map<String, dynamic>> salesData = responseBody.cast<Map<String, dynamic>>();
              if (salesData.isNotEmpty) {
                allSalesOpportunities.addAll(salesData);
              }
            }
          }).toList();

          await Future.wait(apiCalls);

          setState(() {
            itemData.clear();
            itemData.addAll(allSalesOpportunities);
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
    }
  }
  String getFormattedDate() {
    return _selectedDay != null
        ? DateFormat('yyyy-MM-dd').format(_selectedDay!)
        : DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF0F1F5),
      body: SafeArea(
        child: Center(
          child: Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            margin: EdgeInsets.all(20),
            child:
            Container(
              width: double.infinity,
              height: double.infinity,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // First Container: Centered date with red color
                      Container(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          DateFormat('dd').format(_selectedDay!),
                          style: TextStyle(
                            fontSize: 42,
                            color: Color(0xFFB40028),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Day of the week
                            Text(
                              DateFormat('EEEE').format(_selectedDay!),
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              DateFormat('MMMM yyyy').format(_selectedDay!),
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black54,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    child: TableCalendar(
                      firstDay: DateTime.utc(2023, 1, 1),
                      lastDay: DateTime.utc(2050, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                        loadUserData() ;                     },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      calendarFormat: CalendarFormat.week,
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        weekendStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        defaultTextStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        todayDecoration: BoxDecoration(
                          color: Color(0xFFB40028),
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        todayTextStyle: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Color(0xFFB40028),
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        selectedTextStyle: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders(
                        selectedBuilder: (context, date, events) => Container(
                          margin: const EdgeInsets.all(4.0),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color(0xFFB40028),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Text(
                            date.day.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        todayBuilder: (context, date, events) => Container(
                          margin: const EdgeInsets.all(4.0),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color(0xFFFFCDD2),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Text(
                            date.day.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 5,),
                  itemData.isEmpty && !isLoading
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
                      ? Center(
                    child: CircularProgressIndicator(
                      color: Color(0xffB40028), // Set the circular loading color
                    ),
                  )
                      : Expanded(
                    child: ListView.builder(
                      itemCount: itemData.length,
                      itemBuilder: (context, index) {
                                   var item = itemData[index];
                                   var cardName = (item['CustomerName']?.toString() ?? 'null');
                                   var cardCode = (item['CustomerCode']?.toString() ?? 'null');
                                   var product = (item['Product']?.toString() ?? 'null');
                                   var contactPerson = (item['ContactPersonName']?.toString() ?? 'null');
                                   var salesPerson = (item['SalesPerson']?.toString() ?? 'null');
                                   var activityDate = (item['ActivityDate']?.toString() ?? 'null');
                                   var content = (item['Content']?.toString() ?? 'null');
                        return Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, top: 10.0, right: 16.0),
                                child: Text(
                                  "$cardName ($cardCode)",
                                  style: TextStyle(
                                    color: Color(0xffB40028),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Divider(color: Colors.grey, thickness: 1),
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            contactPerson,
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
                                          SizedBox(height: 10),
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
                                    ),
                                    Expanded(
                                      child: Column(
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
                                          SizedBox(height: 10),
                                          Text(
                                            activityDate,
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            "Activity Date",
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  content,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
