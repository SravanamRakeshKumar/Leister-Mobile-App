// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:leister_app/Exhibition/ExhibitionDetails.dart';
// import 'package:leister_app/Exhibition/ImageScan.dart';
// import 'package:flutter/services.dart';
// import 'package:leister_app/DBServices/ExhibitionService.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../DBServices/ServiceLayerService/DropdownService.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
//
// class ScanDetails extends StatefulWidget {
//   final String exhibitionId;
//   final String scannedText;
//
//   const ScanDetails({
//     Key? key,
//     required this.exhibitionId,
//     required this.scannedText,
//   }) : super(key: key);
//
//   @override
//   _ExhibitionFabState createState() => _ExhibitionFabState();
// }
//
// class _ExhibitionFabState extends State<ScanDetails> {
//   @override
//   void initState() {
//     super.initState();
//     print('Scanned Text: ${widget.scannedText}');
//     getSessionId();
//     print("Exhibition ID-----------------------------------: ${widget.exhibitionId}");
//   }
//
//   String companyname = '';
//   String mobileno = '';
//   String email = '';
//   String name = '';
//   String address1 = '';
//   String street = '';
//   String city = '';
//   String block = '';
//   String zipcode = '';
//   String telephone = '';
//   String website = '';
//   String contactmobile = '';
//   String contacttitle = '';
//   String contactemail = '';
//   String address2 = '';
//   String gstno = '';
//
//   // Error
//   String companynameError = '';
//   String mobilenoError = '';
//   String emailError = '';
//   String nameError = '';
//   String address1Error = '';
//   String streetError = '';
//   String cityError = '';
//   String blockError = '';
//   String zipcodeError = '';
//   String source1Error = '';
//   String source2Error = '';
//   String stateError = '';
//   String regionError = '';
//
//   // Field Controllers
//   TextEditingController companynameController = TextEditingController();
//   TextEditingController mobilenoController = TextEditingController();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController nameController = TextEditingController();
//   TextEditingController address1Controller = TextEditingController();
//   TextEditingController streetController = TextEditingController();
//   TextEditingController cityController = TextEditingController();
//   TextEditingController blockController = TextEditingController();
//   TextEditingController zipcodeController = TextEditingController();
//   TextEditingController telephoneController = TextEditingController();
//   TextEditingController websiteController = TextEditingController();
//   TextEditingController contactmobileController = TextEditingController();
//   TextEditingController contacttitleController = TextEditingController();
//   TextEditingController contactemailController = TextEditingController();
//   TextEditingController address2Controller = TextEditingController();
//   TextEditingController gstnoController = TextEditingController();
//
//   // Method to simulate getting a session ID (use your real logic here)
//   Future<void> getSessionId() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? sessionId = prefs.getString('sessionId');
//     print("Session ID: $sessionId");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Exhibition FAB")),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // Displaying the scanned text in a card
//             Card(
//               elevation: 3,
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text("Scanned Text", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//                     SizedBox(height: 10),
//                     Text(
//                       widget.scannedText.isNotEmpty
//                           ? widget.scannedText
//                           : "No scanned text available.",
//                       style: TextStyle(fontSize: 16),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: 20),
//
//             // You can add form fields here if needed (for example):
//             _buildTextField("Company Name", companynameController),
//             _buildTextField("Mobile No.", mobilenoController),
//             _buildTextField("Email", emailController),
//             _buildTextField("Name", nameController),
//             _buildTextField("Address 1", address1Controller),
//             _buildTextField("Street", streetController),
//             _buildTextField("City", cityController),
//             _buildTextField("Block", blockController),
//             _buildTextField("Zip Code", zipcodeController),
//             _buildTextField("Telephone", telephoneController),
//             _buildTextField("Website", websiteController),
//             _buildTextField("Contact Mobile", contactmobileController),
//             _buildTextField("Contact Title", contacttitleController),
//             _buildTextField("Contact Email", contactemailController),
//             _buildTextField("Address 2", address2Controller),
//             _buildTextField("GST No.", gstnoController),
//
//             // Button for saving or proceeding
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 // Handle form submission or next steps here
//                 // For example, you could save the form or navigate to another screen.
//                 print("Form submitted with exhibition ID: ${widget.exhibitionId}");
//               },
//               child: Text("Submit"),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Helper method for creating text input fields
//   Widget _buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
// }
