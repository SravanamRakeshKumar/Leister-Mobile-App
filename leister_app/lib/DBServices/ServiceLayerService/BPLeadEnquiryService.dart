import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';

const String enquiryleadUrl = "/OLED";
const String updateleadUrl = "/OLED";
class BpLeadEnquiryService {

  static Future<http.Response> addBPEnquiry(Map<String, dynamic> data) async {
    try {
      final String jsonData = jsonEncode(data);
      final response = await ServiceLayerServiceHttp.post(enquiryleadUrl, data);  // Now it's a string
      print('Response URL: $enquiryleadUrl');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> updatBPenquirty(String cardcode ,Map<String, dynamic> data) async {
    try {
      final url = "$updateleadUrl('$cardcode')";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

}
