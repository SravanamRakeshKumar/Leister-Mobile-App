import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String selectUserMappingLeadUrl = "userMappings";
const String selectBlineLeadUrl = "userMappings/bline";


class UserMappingService {
  static Future<http.Response> selectusermaping(String costCenter) async {
    try {
      final url = "$selectUserMappingLeadUrl/$costCenter";
      final response = await ApihttpService.get(url);
      print('response------------------user: $url');
      print('response------------------user: $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectTotalLead: $error');
      throw error;
    }
  }
  static Future<http.Response> selectBlineAddlead(String bline) async {
    try {
      final url = "$selectBlineLeadUrl/$bline";
      final response = await ApihttpService.get(url);
      print('response------------------user: $url');
      // print('response------------------user: $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectTotalLead: $error');
      throw error;
    }
  }


}

