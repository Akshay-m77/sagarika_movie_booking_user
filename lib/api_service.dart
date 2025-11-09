import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constant.dart'; // Make sure to import your ApiConstants

class ApiService {
  final String apiKey = ApiConstants.apiKey; // Use your API key from ApiConstants

  // Private method to construct headers
  Map<String, String> _getHeaders({bool isPost = false}) {
    return {
      // 'Authorization': '$apiKey',
      'Content-Type': 'application/json',
    };
  }

  // GET request method with optional query parameters
  Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint')
        .replace(queryParameters: queryParams);

    print('📤 [GET REQUEST]');
    print('➡️ URL: $uri');
    print('🧾 Headers: ${_getHeaders()}');
    if (queryParams != null) print('🔍 Query Params: $queryParams');

    try {
      final response = await http.get(uri, headers: _getHeaders());

      print('📥 [GET RESPONSE]');
      print('🔢 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (error) {
      print('❌ Error during GET request: $error');
      throw Exception('Error occurred during GET request: $error');
    }
  }

  // POST request method
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    print('📤 [POST REQUEST]');
    print('➡️ URL: $uri');
    print('🧾 Headers: ${_getHeaders(isPost: true)}');
    print('📦 Body: ${jsonEncode(body)}');

    try {
      final response = await http.post(
        uri,
        headers: _getHeaders(isPost: true),
        body: jsonEncode(body),
      );

      print('📥 [POST RESPONSE]');
      print('🔢 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to post data: ${response.statusCode}');
      }
    } catch (error) {
      print('❌ Error during POST request: $error');
      throw Exception('Error occurred during POST request: $error');
    }
  }

  // DELETE request method
  Future<dynamic> delete(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    print('📤 [DELETE REQUEST]');
    print('➡️ URL: $uri');
    print('🧾 Headers: ${_getHeaders(isPost: true)}');
    print('🗑️ Body: ${jsonEncode(body)}');

    try {
      final response = await http.delete(
        uri,
        headers: _getHeaders(isPost: true),
        body: jsonEncode(body),
      );

      print('📥 [DELETE RESPONSE]');
      print('🔢 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body.isNotEmpty ? response.body : "{}"}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return jsonDecode(response.body.isNotEmpty ? response.body : '{}');
      } else {
        throw Exception('Failed to delete data: ${response.statusCode}');
      }
    } catch (error) {
      print('❌ Error during DELETE request: $error');
      throw Exception('Error occurred during DELETE request: $error');
    }
  }
}
