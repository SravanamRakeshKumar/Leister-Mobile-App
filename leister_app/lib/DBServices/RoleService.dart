import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String Roleurl = "api/UserRoleMapping";
const String RoleagainstmoduleUrl = "api/Role/getByName";
const String Roleagainstmodule = "api/Role/getByName";
const String AddrolemappingdefaultUrl = "api/UserRoleMapping/create";


class RoleService {
  static Future<http.Response> selectRole(String userCode) async {
    try {
      final url =
          "$Roleurl/$userCode";
      print('Response Status CodeselectRole -----------------------: ${url}');

      final response = await ApihttpService.get(url);
      print('Response Status Code selectRole: ${response.statusCode}');
      print('Response Body selectRole: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectRole: $error');
      throw error;
    }
  }

  static Future<http.Response> Roleagainstmodule(String role) async {
    try {
      final url =
          "$RoleagainstmoduleUrl/$role";
      // print('Response Status Code Roleagainstmodule: ${url}');

      final response = await ApihttpService.get(url);
      // print('Response Status Code Roleagainstmodule: ${response.statusCode}');
      // print('Response Body Roleagainstmodule: ${response.body}');
      return response;
    } catch (error) {
      print('Error in Roleagainstmodule: $error');
      throw error;
    }
  }

  static Future<http.Response> Addrolemappingdefault(
       Map<String, dynamic> data) async {
    try {
      final url = "$AddrolemappingdefaultUrl";
      print('Response Status Code Roleagainstmodule: ${url}');
      final response = await ApihttpService.post(url, data);
      print('Add Role  Status Code : ${response.statusCode}');
      return response;
    } catch (error) {
      print('Error in Addrolemappingdefault: $error');
      throw error;
    }
  }
}
