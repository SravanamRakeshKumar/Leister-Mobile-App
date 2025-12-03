// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:leister_app/DBServices/NotifyService.dart';
// import 'package:leister_app/Dashboard.dart';
//
// class NotificationScreen extends StatefulWidget {
//   @override
//   _NotificationScreenState createState() => _NotificationScreenState();
// }
//
// class _NotificationScreenState extends State<NotificationScreen> {
//   List<dynamic> notifications = [];
//   bool _isLoading = false;
//   String selectedStatus = "unread"; // Default: Fetch unread notifications
//   final Color activeColor = Color(0xFFB40028);
//   bool leadStatus = false;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchNotifications(selectedStatus);
//   }
//
//   Future<void> fetchNotifications(String status) async {
//     setState(() => _isLoading = true);
//
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? salesPersonCode =
//     prefs.getString('salesPersonCodefetchNotifications');
//
//     print("🟡 salesPersonCode from SharedPreferences: $salesPersonCode");
//
//     if (salesPersonCode == null || salesPersonCode.isEmpty) {
//       print("❌ salesPersonCode not found in SharedPreferences");
//       setState(() => _isLoading = false);
//       return;
//     }
//
//     print("📩 Fetching notifications for salesPersonCode: $salesPersonCode, status: $status");
//
//     try {
//       List<dynamic> data = await Notifyservice.getNotifications(salesPersonCode, status);
//       setState(() {
//         notifications = data;
//         selectedStatus = status;
//         _isLoading = false;
//       });
//       print("✅ Notifications fetched successfully. Count: ${data.length}");
//     } catch (error) {
//       print("🚨 Error fetching notifications: $error");
//       setState(() => _isLoading = false);
//     }
//   }
//   Future<void> fetchLeadEnquiryNotifications(String status) async {
//     setState(() => _isLoading = true);
//
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? salesPersonCode =
//     prefs.getString('salesPersonCodefetchNotifications');
//
//     print("🟡 salesPersonCode from SharedPreferences: $salesPersonCode");
//
//     if (salesPersonCode == null || salesPersonCode.isEmpty) {
//       print("❌ salesPersonCode not found in SharedPreferences");
//       setState(() => _isLoading = false);
//       return;
//     }
//
//     print("📩 Fetching notifications for salesPersonCode: $salesPersonCode, status: $status");
//
//     try {
//       List<dynamic> data = await Notifyservice.getNotifications(salesPersonCode, status);
//       setState(() {
//         notifications = data;
//         selectedStatus = status;
//         _isLoading = false;
//       });
//       print("✅ Notifications fetched successfully. Count: ${data.length}");
//     } catch (error) {
//       print("🚨 Error fetching notifications: $error");
//       setState(() => _isLoading = false);
//     }
//   }
//   Future<void> fetchMarkasread(String notificationId) async {
//     setState(() => _isLoading = true);
//
//     try {
//       await Notifyservice.updateNotificationStatus(notificationId);
//       fetchNotifications(selectedStatus); // Refresh after marking as read
//     } catch (error) {
//       print("Error marking notification as read: $error");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardScreen()),
//               (route) => false,
//         );
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: const Color(0xffB40028),
//           title: const Text(
//             'Notification',
//             style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             color: Colors.white,
//             onPressed: () {
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => DashboardScreen()),
//                     (Route<dynamic> route) => false,
//               );
//             },
//           ),
//         ),
//         backgroundColor: const Color(0xffF0F1F5),
//         body: Column(
//           children: [
//             SizedBox(height: 10),
//             // Read/Unread Buttons
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 OutlinedButton(
//                   onPressed: () => fetchNotifications("unread"),
//                   style: OutlinedButton.styleFrom(
//                     side: BorderSide(color: selectedStatus == "unread" ? activeColor : Colors.grey),
//                   ),
//                   child: Text("Unread", style: TextStyle(color: selectedStatus == "unread" ? activeColor : Colors.black)),
//                 ),
//                 SizedBox(width: 10),
//                 OutlinedButton(
//                   onPressed: () => fetchNotifications("read"),
//                   style: OutlinedButton.styleFrom(
//                     side: BorderSide(color: selectedStatus == "read" ? activeColor : Colors.grey),
//                   ),
//                   child: Text("Read", style: TextStyle(color: selectedStatus == "read" ? activeColor : Colors.black)),
//                 ),
//               ],
//             ),
//             SizedBox(height: 10),
//             Expanded(
//               child: _isLoading
//                   ? Center(child: CircularProgressIndicator(color: activeColor))
//                   : notifications.isEmpty
//                   ? Center(child: Text('No Data', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20)))
//                   : ListView.builder(
//                 itemCount: notifications.length,
//                 itemBuilder: (context, index) {
//                   var item = notifications[index];
//                   var cardName = item['SENDER_COMPANY']?.toString() ?? 'null';
//                   var name = item['SENDER_NAME']?.toString() ?? 'null';
//                   var mobile = item['SENDER_EMAIL']?.toString() ?? 'null';
//                   var subject = item[' SUBJECT']?.toString() ?? 'null';
//                   var notificationId = item['_id']?.toString() ?? 'null'; // Ensure this field exists
//                   print("Notification Object%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%: $notifications");
//                   return Card(
//                     color: Colors.white,
//                     elevation: 4,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween, // Aligns title left and button right
//                             children: [
//                               Expanded( // Prevents overflow and allows wrapping if needed
//                                 child: Text(
//                                   cardName,
//                                   style: TextStyle(
//                                     color: Color(0xffB40028),
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                   overflow: TextOverflow.ellipsis, // Avoids text overflow issues
//                                 ),
//                               ),
//                               if (selectedStatus == "unread") // Show button only for unread notifications
//                                 ElevatedButton(
//                                   onPressed: () => fetchMarkasread(notificationId),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.green,
//                                     // padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
//                                   ),
//                                   child: Text(
//                                     "Read",
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//
//                           Divider(color: Color(0xffE7E9EE), thickness: 1.5, height: 10),
//                           SizedBox(height: 8),
//                           Text(
//                             name,
//                             style: TextStyle(
//                               color: Colors.black,
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           SizedBox(height: 6),
//                           Text(
//                             mobile,
//                             style: TextStyle(
//                               color: Colors.grey[700],
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//
//
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leister_app/DBServices/NotifyService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:intl/intl.dart';
class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}
class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic> notifications = [];
  List<dynamic> leadEnquiryNotifications = [];
  List<dynamic> mergedNotifications = [];
  bool _isLoading = false;
  bool leadStatus = false;
  final Color activeColor = Color(0xFFB40028);
  @override
  void initState() {
    super.initState();
    fetchMergedNotifications( false);
  }
  Future<void> fetchMergedNotifications(bool leadStat) async {
    setState(() => _isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardCode = prefs.getString('CardCode');

    if (cardCode == null || cardCode.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final leadData = await Notifyservice.getLeadEnquiryNotificationData(cardCode, leadStat);

      // ✅ Sort by leadId in descending order (newest first)
      leadData.sort((a, b) {
        final numA = int.tryParse(a['leadId']?.toString() ?? '0') ?? 0;
        final numB = int.tryParse(b['leadId']?.toString() ?? '0') ?? 0;
        return numB.compareTo(numA); // descending
      });

      setState(() {
        leadEnquiryNotifications = leadData;
        mergedNotifications = leadData;
        leadStatus = leadStat;
        _isLoading = false;
      });

      print("✅ Merged notifications fetched and sorted: ${leadData.length}");

    } catch (error) {
      print("🚨 Error fetching merged notifications: $error");
      setState(() => _isLoading = false);
    }
  }

  Future<void> markNotificationAsRead(dynamic item) async {
    setState(() => _isLoading = true);
    try {

        await Notifyservice.updateLeadEnquiryNotification(item['id']);

      await fetchMergedNotifications(leadStatus);
    } catch (error) {
      print("Error marking as read: $error");
    } finally {
      setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xffB40028),
          title: const Text('Notification', style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );
            },
          ),
        ),
        backgroundColor: const Color(0xffF0F1F5),
        body: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => fetchMergedNotifications(false),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: (leadStatus == false) ? activeColor : Colors.grey),
                  ),
                  child: Text("Unread", style: TextStyle(color: (leadStatus == false) ? activeColor : Colors.black)),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => fetchMergedNotifications(true),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: (leadStatus == true) ? activeColor : Colors.grey),
                  ),
                  child: Text("Read", style: TextStyle(color: ( leadStatus == true) ? activeColor : Colors.black)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: activeColor))
                  : mergedNotifications.isEmpty
                  ? const Center(child: Text('No Data', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20)))
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),

                itemCount: mergedNotifications.length,
                itemBuilder: (context, index) {
                  final item = mergedNotifications[index];
                    final bpName = item['bpName'] ?? 'null';
                    final leadNum = item['leadId'] ?? '';
                    final salesPerson = item['salesPersonName'] ?? '';
                    final dateString = item['startDate'] ?? '';
                    String formattedDate = "";

                    if (dateString.isNotEmpty) {
                      try {
                        final date = DateTime.parse(dateString);
                        formattedDate = DateFormat("dd-MM-yyyy").format(date);
                      } catch (e) {
                        formattedDate = dateString;
                      }
                    }
                    final bpCode = item['bpCode'] ?? '';

                    return Card(
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text("${bpName} (${bpCode})",
                                      style: TextStyle(color: activeColor, fontSize: 16, fontWeight: FontWeight.bold)),
                                ),
                                if (leadStatus == false) ...[
                                  ElevatedButton(
                                    onPressed: () => markNotificationAsRead(item),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15), // ✅ Border radius 10
                                      ),
                                    ),
                                    child: const Text(
                                      "Read",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ]

                              ],
                            ),
                            const Divider(),
                            Text("$leadNum", style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 5),
                            Text("$salesPerson", style: TextStyle(color: Colors.grey[700])),
                            const SizedBox(height: 5),
                            Text("$formattedDate", style: TextStyle(color: Colors.black87)),
                          ],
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
