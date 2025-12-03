import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';

const String segmentUrl = "/SQLQueries('SegmentDropDown')/List";
const String contactPersonUrl = "/SQLQueries('ContactPersonDropDownAgainstCardcode')/List";
const String applicationUrl = "/SQLQueries('ApplicationDropDown')/List";
const String source1Url = "/SQLQueries('Source1DropDown')/List";
const String source2Url = "/SQLQueries('Source2DropDown')/List";
const String stagesUrl = "/SQLQueries('StageKeyDropDown')/List";
const String closingReasonUrl = "/SQLQueries('ReasonforClosingDropdown')/List";
const String salespersonUrl = "/SQLQueries('SalesPersonDropDown')/List";
const String regionUrl = "/SQLQueries('GroupList')/List";
const String stateUrl = "/SQLQueries('StateDropDown')/List";
const String IndustryUrl = "/SQLQueries('Industry')/List";
const String blineUrl = "/SQLQueries('BusinessLineDropDown')/List";
const String warehouseUrl = "/SQLQueries('WarehouseDropDown')/List";
const String leadstatusUrl = "/SQLQueries('LMStatus')/List";
const String leadQualificationUrl = "/SQLQueries('LMQualification')/List";
const String leadsegmentUrl = "/SQLQueries('LMSegment')/List";
const String leadBlineUrl = "/SQLQueries('LMBline')/List";
const String leadSalesPersonUrl = "/SQLQueries('LMFSEDropdown')/List";
const String leaveRequestDropdownUrl = "/SQLQueries('LeaveRequestTypeDropdown')/List";
const String addLeadCityDropdownUrl = "/SQLQueries('CityListAll')/List";
const String addLeadStateDropdownUrl = "/SQLQueries('StateListAll')/List";
const String productDropdownUrl = "/SQLQueries('ProductListDropDown')/List";
const String assignleadleadstatusUrl = "/SQLQueries('LMStatus')/List";
const String industryDropdownUrl = "/SQLQueries('IndustryDropdown')/List";
const String getSOAddActivity="/SQLQueries('SOAddActivity')/List";
const String selectActivityTypeDropdownUrl="/SQLQueries('ActivityTypeDropDown')/List";

class DropdownService {
  static Future<http.Response> selectSegment() async {
    try {
      final response = await ServiceLayerServiceHttp.get(segmentUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectContactPerson(String cardCode) async {
    try {
      final url = "$contactPersonUrl?Cardcode='$cardCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectContactPerson: $error');
      throw error;
    }
  }
  static Future<http.Response> selectApplication() async {
    try {
      final response = await ServiceLayerServiceHttp.get(applicationUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectSource1() async {
    try {
      final response = await ServiceLayerServiceHttp.get(source1Url);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectSource2( String Source1) async {
    try {
      final url = "$source2Url?Source1='$Source1'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectContactPerson: $error');
      throw error;
    }
  }
  static Future<http.Response> selectStages() async {
    try {
      final response = await ServiceLayerServiceHttp.get(stagesUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectReason() async {
    try {
      final response = await ServiceLayerServiceHttp.get(closingReasonUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectSalesperson() async {
    try {
      final response = await ServiceLayerServiceHttp.get(salespersonUrl);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectregion() async {
    try {
      final response = await ServiceLayerServiceHttp.get(regionUrl);
      // print('Response in : $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectstate() async {
    try {
      final response = await ServiceLayerServiceHttp.get(stateUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }

  static Future<http.Response>selectIndustry() async {
    try {
      final response = await ServiceLayerServiceHttp.get(IndustryUrl);

      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectbline() async {
    try {
      final response = await ServiceLayerServiceHttp.get(blineUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectwarehouse() async {
    try {
      final response = await ServiceLayerServiceHttp.get(warehouseUrl);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectleadstatus() async {
    try {
      final response = await ServiceLayerServiceHttp.get(leadstatusUrl);
      // print('Response in : $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectleadQualification() async {
    try {
      final response = await ServiceLayerServiceHttp.get(leadQualificationUrl);
      // print('Response in : $response');
      // print('Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectleadsegment() async {
    try {
      final response = await ServiceLayerServiceHttp.get(leadsegmentUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectleadbline() async {
    try {
      final response = await ServiceLayerServiceHttp.get(leadBlineUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectleadsalesPerson(String salesPersonCode) async {
    try {
      final url = "$leadSalesPersonUrl?salesPersonCode='$salesPersonCode'";

      final response = await ServiceLayerServiceHttp.get(url);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response>selectLeaveRequestDropdown() async {
    try {
      final url = "$leaveRequestDropdownUrl";

      final response = await ServiceLayerServiceHttp.get(url);

      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectAddLeadCityDropdown() async {
    try {
      final response = await ServiceLayerServiceHttp.get(addLeadCityDropdownUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectAddStateDropdown() async {
    try {
      final response = await ServiceLayerServiceHttp.get(addLeadStateDropdownUrl);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectProduct( String application) async {
    try {
      final url = "$productDropdownUrl?Application='$application'";
      final response = await ServiceLayerServiceHttp.get(url);
      print('url in : $url');
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectContactPerson: $error');
      throw error;
    }
  }
  static Future<http.Response> selectassignleaddropdown() async {
    try {
      final response = await ServiceLayerServiceHttp.get(assignleadleadstatusUrl);
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectIndustryDropdown() async {
    try {
      final response = await ServiceLayerServiceHttp.get(industryDropdownUrl);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }

  static Future<http.Response> getSOAddActivityLine( String OpprId) async {
    try {
      final url = "$getSOAddActivity?OpprId='$OpprId'";
      final response = await ServiceLayerServiceHttp.get(url);
      print('url in : $url');
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }
  static Future<http.Response> selectActivityTypeDropdown() async {
    try {
      final response = await ServiceLayerServiceHttp.get(selectActivityTypeDropdownUrl);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in getExposByUserId: $error');
      throw error;
    }
  }


}
