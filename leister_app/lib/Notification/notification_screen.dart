// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'notification_service.dart';
// import 'notification_detail_screen.dart';
//
// class NotificationScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<NotificationService>(
//       builder: (context, notificationService, child) {
//         var unreadNotifications =
//         notificationService.notifications.where((n) => !n.isRead).toList();
//         var readNotifications =
//         notificationService.notifications.where((n) => n.isRead).toList();
//
//         return Scaffold(
//           appBar: AppBar(title: Text('Notifications')),
//           body: ListView(
//             children: [
//               if (unreadNotifications.isNotEmpty) ...[
//                 Padding(
//                   padding: EdgeInsets.all(10),
//                   child: Text("Unread", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 ),
//                 ...unreadNotifications.map((n) => _buildNotificationItem(n, context)).toList(),
//               ],
//               if (readNotifications.isNotEmpty) ...[
//                 Padding(
//                   padding: EdgeInsets.all(10),
//                   child: Text("Read", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 ),
//                 ...readNotifications.map((n) => _buildNotificationItem(n, context)).toList(),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildNotificationItem(NotificationModel notification, BuildContext context) {
//     return ListTile(
//       title: Text(notification.title, style: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold)),
//       subtitle: Text(notification.message),
//       trailing: notification.isRead ? null : Icon(Icons.circle, color: Colors.blue, size: 10), // Indicator for unread notifications
//       onTap: () {
//         Provider.of<NotificationService>(context, listen: false).markAsRead(notification.id);
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => NotificationDetailScreen(notification),
//           ),
//         );
//       },
//     );
//   }
// }
