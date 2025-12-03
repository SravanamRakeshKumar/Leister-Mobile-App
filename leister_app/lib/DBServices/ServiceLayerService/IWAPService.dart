import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';


const String  selectIndustryIWAPUrl="/SQLQueries('IWAPIndustryDropDown')/List";
const String  selectApplicationIWAPUrl="/SQLQueries('IWAPApplicationDropDown')/List";
const String  selectProductIWAPUrl="/SQLQueries('IWAPProductDropDown')/List";

class IWAPService {
 
  static Future<http.Response> selectIndustryIWAP( String cardCode) async {
    try {
      final url = "$selectIndustryIWAPUrl?cardCode='$cardCode'";
      print('Response stages URL: $url');

      final response = await ServiceLayerServiceHttp.get(url);
      print('Response stages Status Code: ${response.statusCode}');
      print('Responsestages  Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> selectApplicationIWAP( String cardCode) async {
    try {
      final url = "$selectApplicationIWAPUrl?cardCode='$cardCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> selectProductIWAP( String cardCode) async {
    try {
      final url = "$selectProductIWAPUrl?cardCode='$cardCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }
}