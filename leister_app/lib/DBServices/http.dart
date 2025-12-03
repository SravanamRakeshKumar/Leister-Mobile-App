import 'dart:convert';
import 'package:http/http.dart' as http;

class ApihttpService {

  // static const String baseUrl = "http://192.168.0.63:8018/";
  static const String baseUrl = "https://sales.leisterindia.com/spring/";
  static const String username = 'admin';
  static const String password = '4qa95IO9VKQkav64md3IutPEXys7InEZN9oWlkFI44r4iIINj2';
  // ✅ Basic Authentication header
  static final String basicAuth =
      'Basic ${base64Encode(utf8.encode('$username:$password'))}';
  // final String basicAuth =
  //     'Basic ' + base64Encode(utf8.encode('$username:$password'));
  static Future<http.Response> post(String apiUrl, dynamic data) async {
    final String fullUrl = '$baseUrl$apiUrl';

    try {
      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode(data),
      );

      return response;
    } catch (e) {
      print('❌ Error in POST: $e');
      rethrow;
    }
  }


// PUT Method
  static Future<http.Response> put(String apiUrl, dynamic data) async {
    final String fullUrl = '$baseUrl$apiUrl';

    try {
      http.Response response = await http.put(
        Uri.parse(fullUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode(data),
      );

      return response;
    } catch (e) {
      print('Error in PUT: $e');
      rethrow;
    }
  }
  // GET Method
  static Future<http.Response> get(String apiUrl) async {
    final String fullUrl = '$baseUrl$apiUrl';
    print('response-----fullUrl-------------------------------- in fullUrl: $fullUrl');
    try {
      http.Response response = await http.get(
        Uri.parse(fullUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
      );
      print('response-----http-------------------------------- in GET: $response');
      return response;
    } catch (e) {
      print('Error in GET: $e');
      rethrow;
    }
  }
  static Future<http.Response> patch(String apiUrl, dynamic data) async {
    final String fullUrl = '$baseUrl$apiUrl';

    try {
      http.Response response = await http.patch(
        Uri.parse(fullUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode(data),
      );

      return response;
    } catch (e) {
      print('Error in PUT: $e');
      rethrow;
    }
  }

}
