import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';

const String selectProductUrl = "/SQLQueries('Product')/List";
const String selectProductPriceUrl = "/SQLQueries('ProductPriceList')/List";
const String selectStockPriceUrl = "/SQLQueries('ProductStockList')/List";

class ProductService {
  static Future<http.Response> selectProduct() async {
    try {
      final response = await ServiceLayerServiceHttp.get(selectProductUrl);
      // print('product Response in getExposByUserId: $response');
      // print('product Status Code: ${response.statusCode}');
      // print('product Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in product: $error');
      throw error;
    }
  }
  static Future<http.Response> selectProductPriceList(String itemCode) async {
    try {
      final url = "$selectProductPriceUrl?ItemCode='$itemCode'";
      final response = await ServiceLayerServiceHttp.get(url);

      // print('product price Response  price URL: $url');
      // print('product price Response price  Status Code: ${response.statusCode}');
      // print('product price Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in product price: $error');
      throw error;
    }
  }
  static Future<http.Response> selectProductStockList(String itemCode) async {
    try {
      final url = "$selectStockPriceUrl?ItemCode='$itemCode'";
      final response = await ServiceLayerServiceHttp.get(url);
      //
      print('product Stock Response URL: $url');
      print('product stock Response Status Code: ${response.statusCode}');
      print('product stock Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in product price: $error');
      throw error;
    }
  }

}
