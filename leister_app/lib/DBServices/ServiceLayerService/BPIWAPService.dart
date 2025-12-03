import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';

const String BPIWAPurl = "/SQLQueries('IWAPGetMethod')/List";

class BPIWAPService {

  static Future<http.Response> selectBpIWAP( String cardCode) async {
    try {
      final url = "$BPIWAPurl?cardCode='$cardCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }

}
