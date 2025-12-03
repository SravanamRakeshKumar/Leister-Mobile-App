import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/Payroll/AttendanceScreen/attendanceReport.dart';


class AttendanceDetails extends StatefulWidget {
  final String empName;
  final String attendancesType;
  final String attendancesDate;
  final String attendancesDuration;
  final String attendances;
  final List<Map<String, dynamic>> attendanceStatus;

  const AttendanceDetails({
    Key? key,
    required this.empName,
    required this.attendancesType,
    required this.attendancesDate,
    required this.attendancesDuration,
    required this.attendances,
    required this.attendanceStatus,
  }) : super(key: key);

  @override
  _AttendanceDetailsState createState() => _AttendanceDetailsState();
}

class _AttendanceDetailsState extends State<AttendanceDetails> {
  late List<Map<String, dynamic>> checkInList;
  late List<Map<String, dynamic>> checkOutList;

  @override
  void initState() {
    super.initState();
    print('----dataspass--${widget.attendanceStatus}');

    checkInList = widget.attendanceStatus
        .where((attendance) => attendance['type'] == 'Check-in')
        .toList();

    checkOutList = widget.attendanceStatus
        .where((attendance) => attendance['type'] == 'Check-out')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => AttendanceReport()),
              (route) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Attendance Details',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => AttendanceReport()),
                    (Route<dynamic> route) => false,
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              child: Card(
                child: Container(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 0,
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
                          Text(
                            widget.empName,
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
                          // height: 10, // Set height to 0 for precise control
                        ),
                        SizedBox(height: 3,),
                        Padding(
                          padding: const EdgeInsets.only(left: 25.0, right: 16.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.attendancesType,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    Text(
                                      "Type",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      widget.attendancesDate,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    Text(
                                      "Date",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.attendances,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    Text(
                                      "Attendances",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      widget.attendancesDuration,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                    Text(
                                      "Duration",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),

                                    SizedBox(height: 10),
                                    Text(
                                      "",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                        fontWeight: FontWeight.normal,
                                      ),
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
            ),
            _buildAttendanceList("Check In", checkInList),
            if (checkOutList.isNotEmpty) ...[
              _buildAttendanceList("Check Out", checkOutList),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceList(String title, List<Map<String, dynamic>> list) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        var attendance = list[index];
        String date = attendance['date'] ?? 'null';
        String time = attendance['time'] ?? 'null';
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
          child: Card(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {},
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(25.0, 0, 0, 0),
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Color(0xffB40028),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Divider(color: Color(0xffE7E9EE), thickness: 2),
                  SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0, right: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(date, style: TextStyle(color: Colors.black, fontSize: 15)),
                              Text("Date", style: TextStyle(color: Colors.grey, fontSize: 15)),
                              SizedBox(height: 10,),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(time,  style: TextStyle(color: Colors.black, fontSize: 15)),
                              Text("Time", style: TextStyle(color: Colors.grey, fontSize: 15)),
                              SizedBox(height: 10,),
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
        );
      },
    );
  }
}
