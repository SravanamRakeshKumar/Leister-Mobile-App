import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';

const String updateReassignurl = "/BusinessPartners";

class ReassignleadEnquiryService {


  static Future<http.Response> updateReassignLeadEnquiry(String code ,Map<String, dynamic> data) async {
    try {
      final url = "$updateReassignurl('$code')";   // <-- add single quotes here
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
