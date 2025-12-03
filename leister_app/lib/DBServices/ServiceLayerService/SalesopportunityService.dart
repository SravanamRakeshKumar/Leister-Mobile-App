import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';

const String SalesOpprtContactPersonUrl = "/SQLQueries('SalesOpprtContactPerson')/List";

class Salesopportunityservice {

  static Future<http.Response> selectSalesOpportunityContactPerson( String cardCode) async {
    try {
      final url = "$SalesOpprtContactPersonUrl?CardCode='$cardCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      return response;
    } catch (error) {
      print('Error in selectActivity: $error');
      throw error;
    }
  }

}
