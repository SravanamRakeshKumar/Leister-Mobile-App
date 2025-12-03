import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:leister_app/DBServices/http.dart';

const String NotifyUrl = "Leads/notifications?salespersonCode=";
const String notifystatusUrl = "update-notify-status";
const String NotifyCountUrl = "Leads/notifications/count?salespersonCode=";
const String LeadEnquiryNotificationDataUrl = "api/notifications/LeadEnquiryData";
const String updateLeadEnquiryNotificationurl = "api/notifications/markLeadRead";

class Notifyservice {
  static Future<List<dynamic>> getNotifications(String salespersonCode, String notifystatus) async {
    try {
      final String url = "$NotifyUrl$salespersonCode&notifyStatus=$notifystatus";
      final response = await ApihttpService.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Decode response
      } else {
        print('Failed to fetch notifications: ${response.statusCode}');
        return [];
      }
    } catch (error) {
      print('Error in getNotifications: $error');
      return [];
    }
  }
  static Future<int> getCountNotifications(String salespersonCode) async {
    try {
      final String url = "$NotifyCountUrl$salespersonCode";
      final response = await ApihttpService.get(url);

      if (response.statusCode == 200) {
        int count = int.tryParse(response.body) ?? 0; // ✅ Convert response to int
        print("API Response Count: $count"); // Debugging log
        return count;
      } else {
        print('Failed to fetch notifications: ${response.statusCode}');
        return 0; // Return 0 in case of failure
      }
    } catch (error) {
      print('Error in getCountNotifications: $error');
      return 0; // Return 0 in case of error
    }
  }

  static Future<bool> updateNotificationStatus(String notificationId) async {
    try {
      final String url = "$notifystatusUrl?uniqueQueryId=$notificationId"; // Assuming API takes notificationId
      final response = await ApihttpService.put(url, {});

      if (response.statusCode == 200) {
        print("Notification status updated successfully.");
        return true;
      } else {
        print("Failed to update notification status: ${response.statusCode}");
        return false;
      }
    } catch (error) {
      print("Error updating notification status: $error");
      return false;
    }
  }

  static Future<List<dynamic>> getLeadEnquiryNotificationData(String costCenter, bool FEnotificationRead) async {
    try {
      final String url = "$LeadEnquiryNotificationDataUrl/$costCenter/$FEnotificationRead/sent"; // ✅ fixed "sent"
      final response = await ApihttpService.get(url);
      print('--------------- String url -----------${url}');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print("✅ Notifications fetched successfully: ${data.length}");
        return data;
      } else {
        print('❌ Failed to fetch notifications: ${response.statusCode}');
        return [];
      }
    } catch (error) {
      print('🚨 Error in getLeadEnquiryNotificationData: $error');
      return [];
    }
  }

  static Future<bool> updateLeadEnquiryNotification(String id) async {
    try {
      final String url = "$updateLeadEnquiryNotificationurl/${id}"; // Assuming API takes notificationId
      final response = await ApihttpService.put(url, {});
      if (response.statusCode == 200) {
        print("Notification status updated successfully.");
        return true;
      } else {
        print("Failed to update notification status: ${response.statusCode}");
        return false;
      }
    } catch (error) {
      print("Error updating notification status: $error");
      return false;
    }
  }
}
