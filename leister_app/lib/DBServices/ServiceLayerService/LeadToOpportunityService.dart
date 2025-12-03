import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';


const String AddLeadToOpportunityUrl = "/SalesOpportunities";
const String  LeadToOppotunityConditionUrl="/SQLQueries('LeadToOppotunityCondition')/List";
class LeadToOpportunityService {
  static Future<http.Response> addLeadToOpportunity( Map<String, dynamic> data) async {
    try {
      final url = "$AddLeadToOpportunityUrl";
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
  static Future<http.Response> LeadToOppotunityCondition( String cardCode,String LeadId) async {
    try {
      final url = "$LeadToOppotunityConditionUrl?cardCode='$cardCode'&LeadId='$LeadId'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }


}