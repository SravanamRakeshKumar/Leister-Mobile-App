import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';


const String StateDropdownUrl = "api/state/data";


class StateDropdownService {

  static Future<http.Response> selectState(Map<String, dynamic> data) async {
    try {
      final url =
          "$StateDropdownUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }



}


