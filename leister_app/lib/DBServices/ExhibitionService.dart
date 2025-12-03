import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart'; // Replace with your actual ApiService file path


const String exceptionAllurl= "api/exhibitions/fetch";
const String addExhibitionToPortalUrl = "api/Expo";
const String getAddExhibitionUrl = "api/Expo/getById";

class ExpoService {
//Add Exception
  static Future<http.Response> selectAllException(Map<String, dynamic> data) async {
    try {
      final url =
          "$exceptionAllurl";
      final response = await ApihttpService.post(url,data);
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  //AddExhibitionToPortal
  static Future<http.Response> addExhibitionToPortal(
      String expoId, Map<String, dynamic> exhibition) async {
    try {
      final url = "$addExhibitionToPortalUrl/$expoId/addExhibition";
      print('Fetching AddExposByUserId from: $url');
      final response = await ApihttpService.put(url, exhibition);
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

  // GetAddExhibition
  // static Future<http.Response> getAddExhibition(String id, String userId) async {
  //   try {
  //     final url = "$getAddExhibitionUrl/$id/$userId";
  //     print('Fetching exhibitions from: $url'); // Print the URL
  //     final response = await ApihttpService.get(url);
  //     return response;
  //   } catch (error) {
  //     print('Error in getAddExhibition: $error');
  //     throw error;
  //   }
  // }

  // static Future<http.Response> getAddExhibition(
  //     String id) async {
  //   try {
  //
  //     // Construct the full URL with query parameters
  //     final uri = Uri.parse("$getAddExhibitionUrl/$id/$userId").replace(queryParameters: queryParams);
  //
  //     print('Fetching exhibitions from: $uri'); // Print the URL for debugging
  //     final response = await ApihttpService.get(uri.toString());
  //     return response;
  //   } catch (error) {
  //     print('Error in getAddExhibition: $error');
  //     throw error;
  //   }
  // }
  static Future<http.Response> getAddExhibition(String id) async {
    try {
      final url = "$getAddExhibitionUrl/id/$id";

      final response = await ApihttpService.get(url);
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('service item   Error in getAddExhibition: $error');
      throw error;
    }
  }

}
