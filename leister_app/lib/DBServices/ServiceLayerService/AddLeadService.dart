import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';


const String AddleadUrl = "/BusinessPartners";

class AddleadService {
  static Future<http.Response> addLead( Map<String, dynamic> data) async {
    try {
      final url = "$AddleadUrl";
      final response = await ServiceLayerServiceHttp.post(url,data);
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