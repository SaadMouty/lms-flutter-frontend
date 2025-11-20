import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'TokenStorage.dart'; // تأكد من صحة المسار

class Api {
  static const String baseURL = "http://10.0.2.2:8000/api/teacher";

  // دالة لبناء الهيدر بشكل ديناميكي
  static Future<Map<String, String>> _buildHeaders({String? token}) async {
    String? _token = token ?? await TokenStorage.getToken();
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> get({
    required String endPoint,
    String? token,
  }) async {
    try {
      final headers = await _buildHeaders(token: token);
      Uri url = Uri.parse('$baseURL$endPoint');
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get data. Status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error during GET request: $e');
    }
  }

  static Future<Map<String, dynamic>> post({
    required String endPoint,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      final headers = await _buildHeaders(token: token);
      final Uri url = Uri.parse('$baseURL$endPoint');
      final response = await http.post(url, headers: headers, body: jsonEncode(data));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to create data. status code ${response.statusCode} with body ${response.body}');
      }
    } catch (e) {
      throw Exception('Error during the POST request: $e');
    }
  }

  static Future<Map<String, dynamic>> put({
    required String endPoint,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      final headers = await _buildHeaders(token: token);
      final Uri url = Uri.parse('$baseURL$endPoint');
      final response = await http.put(url, headers: headers, body: jsonEncode(data));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to update data. status code ${response.statusCode} with body ${response.body}');
      }
    } catch (e) {
      throw Exception('Error during PUT request: $e');
    }
  }

  static Future<Map<String, dynamic>> delete({
    required String endPoint,
    Map<String, dynamic>? data,
    String? token,
  }) async {
    try {
      final headers = await _buildHeaders(token: token);
      final Uri url = Uri.parse('$baseURL$endPoint');
      final response = await http.delete(
        url,
        headers: headers,
        body: data != null ? jsonEncode(data) : null,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to delete data. status code ${response.statusCode} with body ${response.body}');
      }
    } catch (e) {
      throw Exception('Error during DELETE request: $e');
    }
  }

  static Future<List<dynamic>> getList({
    required String endPoint,
    String? token,
  }) async {
    try {
      final headers = await _buildHeaders(token: token);
      Uri url = Uri.parse('$baseURL$endPoint');
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception(
          'Failed to get data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error during GET request: $e');
    }
  }
}
