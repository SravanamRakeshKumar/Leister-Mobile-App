import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';

const String enquiryleadUrl = "/OLED";
const String leadcodeupdateUrl = "/SQLQueries('LeadCode')/List";

class UnAssignedService {
  static Future<http.Response> addEnquiry(Map<String, dynamic> data) async {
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
  static Future<http.Response> updateleadNumber(String Cardcode) async {
    try {

      final url = "$leadcodeupdateUrl?Cardcode='$Cardcode'";
      final response = await ServiceLayerServiceHttp.get(url);
      print('Response URL: $enquiryleadUrl');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }

}
