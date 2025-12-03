import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart'; // Ensure correct path

const String sendOTPUrl = "otp/send";
const String verifyOTPUrl = "otp/verify";
const String changepasswordUrl = "changepassword?costCenter=";

class PasswordService {
  // Method to send OTP
  static Future<http.Response> sendOTP(String email) async {
    try {
      final String url = Uri.parse("$sendOTPUrl?email=$email").toString();
      final response = await ApihttpService.post(url, {}); // Explicit empty JSON body

      print('Request URL: $response');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in sendOTP: $error');
      throw Exception("Failed to send OTP: $error");
    }
  }

  // Method to verify OTP
  static Future<http.Response> verifyOTP(String email, String otp) async {
    try {
      final String url = Uri.parse("$verifyOTPUrl?email=$email&otp=$otp").toString();
      final response = await ApihttpService.post(url, {});



      return response;
    } catch (error) {
      print('Error in verifyOTP: $error');
      throw Exception("Failed to verify OTP: $error");
    }
  }

  static Future<http.Response> changepassword(
      String usercode, String password, Map<String, dynamic> data) async {
    try {
      final url = "$changepasswordUrl$usercode&newPassword=$password";
      final response = await ApihttpService.put(url, data);
      print('Request URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in changepassword: $error');
      throw error;
    }
  }
}
