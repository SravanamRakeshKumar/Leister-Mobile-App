import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

import 'ServiceLayerService/ServiceLayerLoginHttp.dart';

const String SelectUnassignLeadUrl = "unassigned-unremarked";
const String UpdateRemarkUrl = "update-remark";
const String AddEnquiryUrl = "AddEnquiry";
const String ReasonDropdownUrl ="/SQLQueries('AssignedLeadsRFSDropdown')/List?RFC=";
class UnassignLeadService {
  static Future<http.Response> selectUnassignedLeads() async {
    try {
      final url = "$SelectUnassignLeadUrl";
      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  static Future<http.Response> updateRemark(String uniqueQueryId, String remark,
     String salespersonCode,String salespersonName,
      Map<String, dynamic> data) async {
    try {
      final url = "$UpdateRemarkUrl?uniqueQueryId=$uniqueQueryId&remark=$remark&salespersonCode=$salespersonCode&salespersonName=$salespersonName";
      final response = await ApihttpService.put(url, data);
      print('Response URL AL  $url');
      print('Response Status AL : ${response.statusCode}');
      print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

  static Future<http.Response>addEnquirty(String uniqueQueryId, String bline,
      String region, String salespersonCode,String salespersonName,String source1,String source2,String leadID, Map<String, dynamic> data) async {
    try {
      final url = "$AddEnquiryUrl/$uniqueQueryId?bline=$bline&region=$region&salespersonCode=$salespersonCode&salespersonName=$salespersonName&source1=$source1&source2=$source2&leadID=$leadID";
      final response = await ApihttpService.put(url, data);

      // // Debug information
      // print('Response URL AL  $url');
      // print('Response Status AL : ${response.statusCode}');
      // print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
  static Future<http.Response> selectReasonforstatus(String selectedRelevant) async {
    try {
      final url = "$ReasonDropdownUrl'${selectedRelevant}'";
      final response = await ServiceLayerLoginHttpService.get(url);
      print('Response URL AL  $url');
      print('Response Status AL : ${response.statusCode}');
      print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

}