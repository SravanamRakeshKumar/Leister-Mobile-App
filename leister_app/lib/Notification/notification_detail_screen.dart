// import 'package:flutter/material.dart';
// import 'notification_service.dart';
//
// class NotificationDetailScreen extends StatelessWidget {
//   final NotificationModel notification;
//
//   NotificationDetailScreen(this.notification);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(notification.title)),
//       body: Padding(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(notification.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//             SizedBox(height: 10),
//             Text(notification.message, style: TextStyle(fontSize: 18)),
//             SizedBox(height: 20),
//             Text("Received on: ${notification.timestamp.toLocal()}"),
//           ],
//         ),
//       ),
//     );
//   }
// }
