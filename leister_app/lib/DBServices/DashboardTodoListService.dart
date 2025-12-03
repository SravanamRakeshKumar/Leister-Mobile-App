import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';


const String selectTodoListUrl = "api/GetRemindersByStatus";
const String updateNotificationUrl = "api/updatenotifyStatus";
const String selectTodoListCountUrl = "api/notifications/acceptedReminderCount";
const String selectTodoListDataUrl = "api/notifications/acceptedReminder";

class DashboardTodoListService {
 static Future<http.Response> selectTodoList(String costcenter, String salespersonCode,String notifyStatus,

    ) async {
    try {
      final url = "$selectTodoListUrl?costcenter=$costcenter&salespersonCode=$salespersonCode&notifyStatus=$notifyStatus";
      final response = await ApihttpService.get(url);
      print(' Choice of Response URL $url');
      print('Choice of Response Status AL : ${response.statusCode}');
      print('Choice of Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
 //update checkout Url
 static Future<http.Response> updateNotification(String id,
     String notificationStatus, Map<String, dynamic> data) async {
   try {
     final url = "$updateNotificationUrl/$id/$notificationStatus";

     final response = await ApihttpService.put(url, data);
     // print('Response URL AL  $url');
     // print('Response Status AL : ${response.statusCode}');
     // print('Response Body : ${response.body}');
     return response;
   } catch (error) {
     print('Error in addExhibitionToPortal: $error');
     throw error;
   }
 }
 static Future<http.Response> selectTodoListConut(String costcenter,String sent) async {
   try {
     final url = "$selectTodoListCountUrl/$costcenter/$sent";
     final response = await ApihttpService.get(url);
     // print('Response URL Accepted   $url');
     print('Response Status AL : ${response.statusCode}');
     print('Response Body : ${response.body}');
     return response;
   } catch (error) {
     print('Error in addExhibitionToPortal: $error');
     throw error;
   }
 }
 static Future<http.Response> selectTodoListData(String costcenter,String sent) async {
   try {
     final url = "$selectTodoListDataUrl/$costcenter/$sent";
     final response = await ApihttpService.get(url);
     print('Response URL Accepted  $url');
     print('Response Status AL : ${response.statusCode}');
     // print('Response Body : ${response.body}');
     return response;
   } catch (error) {
     print('Error in addExhibitionToPortal: $error');
     throw error;
   }
 }

}


