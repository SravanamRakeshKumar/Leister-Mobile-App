import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class ServiceLayerLoginHttpService {
  static const String _baseApiUrl = "https://sales.leisterindia.com/node/sap";
  // static const String _baseApiUrl = "http://192.168.0.63:5001/sap";
  static Future<http.Response> get(String apiUrl) async {
    final String url = '$_baseApiUrl$apiUrl';
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    print('Sending GET request to URL: $url');
    print('Request Headers: $headers');

    try {
      HttpClient httpClient = HttpClient();
      httpClient.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      IOClient ioClient = IOClient(httpClient);

      final response = await ioClient.get(Uri.parse(url), headers: headers);
      return response;
    } catch (error) {
      print('GET request error: $error');
      rethrow;
    }
  }
  /// Example POST method (if needed)
  static Future<http.Response> post(String apiUrl, dynamic data, [String id = '']) async {
    final String url = id.isNotEmpty ? '$_baseApiUrl$apiUrl/$id' : '$_baseApiUrl$apiUrl';
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    try {
      HttpClient httpClient = HttpClient();
      httpClient.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      IOClient ioClient = IOClient(httpClient);

      final response = await ioClient.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
      return response;
    } catch (error) {
      print('Error during POST request: $error');
      throw error;
    }
  }
}
