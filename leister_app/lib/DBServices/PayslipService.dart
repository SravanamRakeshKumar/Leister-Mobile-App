import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart';


const String addPayslipUrl = "api/Payslip/download";

class PayslipService {
  //Add
  static Future<http.Response> addPayslip(Map<String, dynamic> data) async {
    try {
      final url = "$addPayslipUrl";
      final response = await ApihttpService.post(url, data);
      print('Response Status Code: ${url}');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

//Get
 
}
