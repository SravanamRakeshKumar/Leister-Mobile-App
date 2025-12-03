import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String selectLeadNumberUrl = "api/generateAddLeadNumber";
const String selectBpCodeUrl = "api/generateEnquiryLeadCode";
const String selectLeadIdUrl = "api/generate";

class LeadNumberService {
  static Future<http.Response> selectLeadNumber() async {
    try {
      final url =
          "$selectLeadNumberUrl";

      print('Request URL: $url');

      final response = await ApihttpService.get(url);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  static Future<http.Response> selectBpCode() async {
    try {
      final url =
          "$selectBpCodeUrl";

      // print('Request URL: $url');

      final response = await ApihttpService.get(url);

      // print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectLeadId() async {
    try {
      final url =
          "$selectLeadIdUrl";

      // print('Request URL: $url');

      final response = await ApihttpService.get(url);
      //
      // print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
}


