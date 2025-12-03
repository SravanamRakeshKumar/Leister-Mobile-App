import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:leister_app/Payroll/LeaveRequest/LeaveRequestReport.dart';


class LeaveRequestDetails extends StatefulWidget {

  final String empName;
  final String fromDate;
  final String toDate;
  final String attchment;
  final String requestDays;
  final String leavetype;
  final String totalLeaveDays;
  final String usedLeaveDays;
  final String balanceLeaveDays;
  final String reason;
  final String status;

  const LeaveRequestDetails({
    Key? key,
    required this.empName,
    required this.fromDate,
    required this.toDate,
    required this.attchment,
    required this.requestDays,
    required this.leavetype,
    required this.totalLeaveDays,
    required this.usedLeaveDays,
    required this.balanceLeaveDays,
    required this.reason,
    required this.status,
  }) : super(key: key);
  @override
  _LeaveRequestDetailsState createState() => _LeaveRequestDetailsState();
}

class _LeaveRequestDetailsState extends State<LeaveRequestDetails> {

  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LeaveRequestReport()),
              (route) => false,
        );
        return false; // Prevent the default back button action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Leave Request Details',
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
              Navigator.of(context).pop(); // Close the alert
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) =>LeaveRequestReport()),
                    (Route<dynamic> route) => false,
              ); // Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body:
        ListView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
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
                          Text(widget.empName,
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
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.leavetype,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Leave",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.toDate,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "To Date",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.totalLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Total Leave Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.balanceLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Balance Leave Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),

                                        SizedBox(height: 7,),
                                        Text(
                                          widget.attchment,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Attchment",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 10,),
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
                                          widget.usedLeaveDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,


                                          ),
                                        ),
                                        Text(
                                          "Used Leave Days",
                                          // "Aval Leave Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.fromDate,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "From Date",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.requestDays,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Request Days",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.reason,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Reason",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                        SizedBox(height: 7,),
                                        Text(
                                          widget.status,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          "Status",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontWeight: FontWeight.normal,

                                          ),
                                        ),
                                      ],
                                    ),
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
              ),
            ),          ],
        ),
      ),
    );
  }
}
