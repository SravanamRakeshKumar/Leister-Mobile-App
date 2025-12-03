// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // class NotificationModel {
// //   final String id;
// //   final String title;
// //   final String message;
// //   bool isRead;
// //   final DateTime timestamp;
// //
// //   NotificationModel({
// //     required this.id,
// //     required this.title,
// //     required this.message,
// //     this.isRead = false,
// //     required this.timestamp,
// //   });
// //
// //   // Convert to JSON
// //   Map<String, dynamic> toJson() => {
// //     "id": id,
// //     "title": title,
// //     "message": message,
// //     "isRead": isRead,
// //     "timestamp": timestamp.toIso8601String(),
// //   };
// //
// //   // Convert from JSON
// //   factory NotificationModel.fromJson(Map<String, dynamic> json) {
// //     return NotificationModel(
// //       id: json["id"],
// //       title: json["title"],
// //       message: json["message"],
// //       isRead: json["isRead"],
// //       timestamp: DateTime.parse(json["timestamp"]),
// //     );
// //   }
// // }
// //
// // class NotificationService with ChangeNotifier {
// //   List<NotificationModel> _notifications = [];
// //
// //   List<NotificationModel> get notifications => _notifications;
// //   int get unreadCount => _notifications.where((n) => !n.isRead).length;
// //
// //   NotificationService() {
// //     _loadNotifications(); // Load notifications when service initializes
// //   }
// //
// //   // Load notifications from SharedPreferences
// //   Future<void> _loadNotifications() async {
// //     SharedPreferences prefs = await SharedPreferences.getInstance();
// //     String? storedData = prefs.getString("notifications");
// //     if (storedData != null) {
// //       List<dynamic> jsonData = json.decode(storedData);
// //       _notifications =
// //           jsonData.map((item) => NotificationModel.fromJson(item)).toList();
// //       notifyListeners();
// //     }
// //   }
// //
// //   // Save notifications to SharedPreferences
// //   Future<void> _saveNotifications() async {
// //     SharedPreferences prefs = await SharedPreferences.getInstance();
// //     List<Map<String, dynamic>> jsonData =
// //     _notifications.map((n) => n.toJson()).toList();
// //     prefs.setString("notifications", json.encode(jsonData));
// //   }
// //
// //   // Add new notification and save
// //   void addNotification(NotificationModel notification) {
// //     _notifications.insert(0, notification);
// //     _saveNotifications();
// //     notifyListeners();
// //   }
// //
// //   // Mark notification as read
// //   void markAsRead(String id) {
// //     var notification = _notifications.firstWhere((n) => n.id == id);
// //     notification.isRead = true;
// //     _saveNotifications();
// //     notifyListeners();
// //   }
// //
// //   // Clear all notifications
// //   Future<void> clearNotifications() async {
// //     _notifications.clear();
// //     SharedPreferences prefs = await SharedPreferences.getInstance();
// //     prefs.remove("notifications");
// //     notifyListeners();
// //   }
// // }
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../DBServices/http.dart';
//
// class NotificationModel {
//   final String id;
//   final String title;
//   final String message;
//   bool isRead;
//   final DateTime timestamp;
//
//   NotificationModel({
//     required this.id,
//     required this.title,
//     required this.message,
//     this.isRead = false,
//     required this.timestamp,
//   });
//
//   // Convert to JSON
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "title": title,
//     "message": message,
//     "isRead": isRead,
//     "timestamp": timestamp.toIso8601String(),
//   };
//
//   // Convert from JSON
//   factory NotificationModel.fromJson(Map<String, dynamic> json) {
//     return NotificationModel(
//       id: json["id"],
//       title: json["title"],
//       message: json["message"],
//       isRead: json["isRead"] ?? false,
//       timestamp: DateTime.parse(json["timestamp"]),
//     );
//   }
// }
//
// class NotificationService with ChangeNotifier {
//   List<NotificationModel> _notifications = [];
//   int _unreadCount = 0;
//   static const String apiUrl = "Leads/notifications/count?salespersonCode=";
//
//   List<NotificationModel> get notifications => _notifications;
//   int get unreadCount => _unreadCount;
//
//   NotificationService() {
//     _loadNotifications();
//     _initializeNotificationCount();
//   }
//
//   // Helper function to get salesPersonCode
//   Future<String?> getSalesPersonCode() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     return prefs.getString('salesPersonCode');
//   }
//
//   // Load notifications from SharedPreferences
//   Future<void> _loadNotifications() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? storedData = prefs.getString("notifications");
//     if (storedData != null) {
//       List<dynamic> jsonData = json.decode(storedData);
//       _notifications =
//           jsonData.map((item) => NotificationModel.fromJson(item)).toList();
//       _unreadCount = _notifications.where((n) => !n.isRead).length;
//       notifyListeners();
//     }
//   }
//
//   // Save notifications to SharedPreferences
//   Future<void> _saveNotifications() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     List<Map<String, dynamic>> jsonData =
//     _notifications.map((n) => n.toJson()).toList();
//     prefs.setString("notifications", json.encode(jsonData));
//   }
//
//   // Initialize unread notification count
//   Future<void> _initializeNotificationCount() async {
//     await fetchNotificationCount();
//   }
//
//   // Fetch unread count from API
//   Future<void> fetchNotificationCount() async {
//     try {
//       String? salesPersonCode = await getSalesPersonCode();
//       if (salesPersonCode == null) return;
//
//       final response = await ApihttpService.get("$apiUrl$salesPersonCode");
//
//       if (response.statusCode == 200) {
//         _unreadCount = jsonDecode(response.body);
//         notifyListeners();
//       } else {
//         print('Failed to fetch notifications: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Error fetching notifications: $error');
//     }
//   }
//
//   // Add new notification and save
//   void addNotification(NotificationModel notification) {
//     _notifications.insert(0, notification);
//     _unreadCount++; // Increase unread count
//     _saveNotifications();
//     notifyListeners();
//   }
//
//   // Mark notification as read
//   void markAsRead(String id) {
//     var notification = _notifications.firstWhere((n) => n.id == id);
//     if (!notification.isRead) {
//       notification.isRead = true;
//       _unreadCount--;
//     }
//     _saveNotifications();
//     notifyListeners();
//   }
//
//   // Clear all notifications
//   Future<void> clearNotifications() async {
//     _notifications.clear();
//     _unreadCount = 0;
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     prefs.remove("notifications");
//     notifyListeners();
//   }
// }
