import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String getTotalLeadUrl = "GetAllLeads";
const String getLeadAssignedUrl = "GetAssignedLeads";
const String getLeadConvertedUrl = "GetConvertedLeads";



class TotalLeadservice {
  static Future<http.Response> selectTotalLead(String fromDate, String toDate, String bline, String region,String salespersonCode) async {
    try {
      final url = "$getTotalLeadUrl?fromDate=$fromDate&toDate=$toDate&bline=&region=&salespersonCode=";
       // print('response------------------in total lead: $url');
      final response = await ApihttpService.get(url);
      // print('response------------------in total lead: $url');
      // print('response------------------in total lead: $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectTotalLead: $error');
      throw error;
    }
  }

  static Future<http.Response> selectLeadAssigned(
      String fromDate, String toDate, String bline, String region,String salespersonCode) async {
    try {
      final url =
          "$getLeadAssignedUrl?fromDate=$fromDate&toDate=$toDate&bline=$bline&region=$region&salespersonCode=$salespersonCode";

      print('Request URL: $url');

      final response = await ApihttpService.get(url);

      //  print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  static Future<http.Response> selectLeadConverted(
      String fromDate, String toDate, String bline, String region,String salespersonCode) async {
    try {
      final url =
          "$getLeadConvertedUrl?fromDate=$fromDate&toDate=$toDate&bline=$bline&region=$region&salespersonCode=$salespersonCode";

      print('Request URL---------selectLeadConverted------------------: $url');

      final response = await ApihttpService.get(url);
     // print('Response Status Code===========================: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in selectLeadConverted: $error');
      throw error;
    }
  }
}

