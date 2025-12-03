import 'package:flutter/material.dart';
import 'package:leister_app/TravelManagement/TravelManagementListView.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:leister_app/TravelManagement/TravelPlan/AddTravelPlan.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravelPlanListView.dart';
class TravellerDetails extends StatefulWidget {
  @override
  TravellerDetailsState createState() => TravellerDetailsState();
}

class TravellerDetailsState extends State<TravellerDetails> {

  String? selectAssociateName;
  List<Map<String, dynamic>> AssociateNameItems = [
    {
      "Name": "Mahalakshmi.T",
      "Code": "M",
    },
  ];
  String? selectTreavellerName;
  List<Map<String, dynamic>> TravellerNameItems = [
    {
      "Name": "Mahalakshmi.T",
      "Code": "M",
    },
  ];

  TextEditingController selectedFileController = TextEditingController();

  void openFiles() async {
    FilePickerResult? resultFile = await FilePicker.platform.pickFiles(
      allowMultiple: false,
    );
    if (resultFile != null) {
      List<PlatformFile> files = resultFile.files;

      setState(() {
        selectedFileController.text = files.first.name;
      });
    }
  }
  void clearSelectedFile() {
    setState(() {
      selectedFileController.clear();
    });
  }
  @override
  void initState() {
    super.initState();

  }
  String responseMessage = "";
  void handleSubmit() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => AddTravelPlan()),
          (Route<dynamic> route) => false, // Removes all previous routes
    );
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => AddTravelPlan(

              )),
              (Route<dynamic> route) => false,
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Traveller Details',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins', // Set the text color of the app bar here
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: Colors.white,
            // onPressed: (){},
            onPressed: () {
              Navigator.of(context).pop(); // Close the alert
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (context) => AddTravelPlan()),
                    (Route<dynamic> route) => false,
              ); // Navigate back to RaiseTicket and remove previous routes
            },
          ),
        ),
        // drawer: DrawerScreen(),
        backgroundColor: Color(0xFFFFFFFF),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            vertical: 25,
            horizontal: 20,
          ),
          children: [
            SizedBox(
              height: 15,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Associate Name', // Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                // Change to int
                value: selectAssociateName, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectAssociateName = newValue;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: AssociateNameItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Associate Name',
                ),
              ),
            ),

            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Traveller Name', // Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Color(
                    0xffE1E2E3), // Gray background color for the container
              ),
              child: DropdownButtonFormField<String>(
                // Change to int
                value: selectTreavellerName, // Store selected SegmentCode
                onChanged: (String? newValue) {
                  setState(() {
                    selectTreavellerName = newValue;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xffB40028),
                  size: 30,
                ),
                items: TravellerNameItems.map((Map<String, dynamic> item) {
                  return DropdownMenuItem<String>(
                    value: item['Code'], // Use SegmentCode (int)
                    child: Text(item['Name'] ?? ''), // Display SegmentName
                  );
                }).toList(),
                hint: Text(
                  'Select Traveller Name',
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Insurance Attachment', // Default style applied here
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Theme(
              data: ThemeData(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Color(0xffB40028), // Change cursor color to green
                  )),
              child: SizedBox(
                height: 53.0, // Adjust the height of TextField
                child: Column(
                  children: [
                    TextField(
                      controller: selectedFileController,
                      readOnly: true,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, right: 10),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        fillColor: Color(0xffE1E2E3),
                        filled: true,
                        suffixIcon: selectedFileController.text.isEmpty
                            ? IconButton(
                          icon: Icon(
                            size: 20,
                            Icons.attach_file_outlined,
                            color: Color(0xffB40028),
                          ),
                          onPressed: openFiles,
                        )
                            : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.delete, // Clear icon
                                size: 20,
                                color:Color(0xffB40028),
                              ),
                              onPressed: clearSelectedFile, // Clear the field
                            ),
                            // IconButton(
                            //   icon: Icon(
                            //     size: 20,
                            //     Icons.attach_file_outlined,
                            //     color: Color(0xffB40028),
                            //   ),
                            //   onPressed: openFiles,
                            // ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            SizedBox(
              height: 45,
              child: ElevatedButton(
                child: Text('Submit'),
                onPressed:handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor:Color(0xffB40028),
                  foregroundColor: Colors.white,
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight:FontWeight.normal ,
                    fontFamily: 'Poppins',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            )




          ],
        ),
      ),
    );
  }
}
