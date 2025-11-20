import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../helper/TokenStorage.dart';
import '../helper/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const String baseUrl = "http://10.0.2.2:8000/api/teacher";

  static Future<List<Map<String, dynamic>>> getMyCourses() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("No token found! Please log in again.");
    }

    final uri = Uri.parse('$baseUrl/view-teacher-courses');
    final res = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Failed: ${res.statusCode} ${res.body}');
    }

    final body = jsonDecode(res.body);
    if (body is Map && body['status'] == true) {
      final courses = (body['data']?['courses'] ?? []) as List;
      return courses.cast<Map<String, dynamic>>();
    }

    throw Exception(body['message'] ?? 'Unexpected response');
  }

  /// Register a new teacher (with file upload)             done
  static Future<Map<String, dynamic>> signUp({
    required String fullName,
    required String userName,
    required String email,
    required String age,
    required String gender,
    required String password,
    required String passwordConfirmation,
    required String bio,
    required String specialization,
    required String filePath, // CV file path
  }) async {
    try {
      final uri = Uri.parse('${Api.baseURL}/register');
      final request = http.MultipartRequest('POST', uri);

      request.fields['full_name'] = fullName;
      request.fields['user_name'] = userName;
      request.fields['email'] = email;
      request.fields['age'] = age;
      request.fields['gender'] = gender;
      request.fields['password'] = password;
      request.fields['password_confirmation'] = passwordConfirmation;
      request.fields['bio'] = bio;
      request.fields['specialization'] = specialization;

      String contentType = 'application/octet-stream';
      if (filePath.endsWith('.pdf')) {
        contentType = 'application/pdf';
      } else if (filePath.endsWith('.doc')) {
        contentType = 'application/msword';
      } else if (filePath.endsWith('.docx')) {
        contentType =
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      }
      final multipartFile = await http.MultipartFile.fromPath(
        'cv',
        filePath,
        contentType: MediaType.parse(contentType),
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);

        // Save token if present
        String? token;
        if (responseData['token'] != null) {
          token = responseData['token'];
        } else if (responseData['data'] != null &&
            responseData['data']['teacher'] != null &&
            responseData['data']['teacher']['api'] != null) {
          token = responseData['data']['teacher']['api'];
        }
        if (token != null) {
          await TokenStorage.saveToken(token);
        }
        return responseData;
      } else {
        throw Exception('Signup failed, status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('An error occurred while trying to signup: $e');
    }
  }

  /// Log in user (teacher)          done
  static Future<Map<String, dynamic>> logIn(
      String email, String password) async {
    try {
      final response = await Api.post(
        endPoint: '/login',
        data: {'email': email, 'password': password},
      );
      print('RAW LOGIN RESPONSE: $response');

      // Save token if present
      if (response["data"] != null &&
          response["data"]["teacher"] != null &&
          response["data"]["teacher"]["api"] != null) {
        await TokenStorage.saveToken(response["data"]["teacher"]["api"]);
        print("Saved TOKEN: ${response["data"]["teacher"]["api"]}");
      } else {
        print("No token found in response!");
      }
      return response;
    } catch (e) {
      throw Exception('Log In Error: $e');
    }
  }

  /// Verify email OTP         done
  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await Api.post(
        endPoint: '/verify-email',
        data: {"email": email, "otp": otp},
      );
      String? token;
      if (response['token'] != null) {
        token = response['token'];
      } else if (response['data'] != null &&
          response['data']['teacher'] != null &&
          response['data']['teacher']['api'] != null) {
        token = response['data']['teacher']['api'];
      }
      if (token != null) {
        await TokenStorage.saveToken(token);
      }
      return response;
    } catch (e) {
      throw Exception('OTP verification error: $e ');
    }
  }

  /// Get teacher profile (returns only the teacher map, not the full response)
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await Api.get(endPoint: '/view-profile');
      print('PROFILE RESPONSE: $response');
      if (response['data'] != null && response['data'][' '] != null) {
        return Map<String, dynamic>.from(response['data'][' ']);
      }
      return null;
    } catch (e) {
      throw Exception('Get Profile Error: $e');
    }
  }

  /// Log out user and clear token         done
  static Future<void> logOut() async {
    try {
      final token = await TokenStorage.getToken();
      print('logout token is $token');

      await Api.get(endPoint: '/logout');

      await TokenStorage.clearToken();
    } catch (e) {
      throw Exception('Log Out Error: $e');
    }
  }

  /// Load the token when the app starts      done

  static Future<String> getToken() async {
    final token = await TokenStorage.getToken();
    print("Token from shared preferences: $token");
    return token ?? '';
  }

  //create course            done

  static Future<Map<String, dynamic>> createCourse({
    required String title,
    required String description,
    required String price,
    required String categoryId,
    required File thumbnail,
    required List<File> videos,
    required List<File> materials,
  }) async {
    final token = await TokenStorage.getToken();
    if (token!.isEmpty) {
      throw Exception("No token found! Please log in again.");
    }

    var uri = Uri.parse('$baseUrl/create-course');
    var request = http.MultipartRequest('POST', uri);

    // Headers
    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';

    // Fields
    request.fields['title'] = title;
    request.fields['description'] = description;
    request.fields['price'] = price;
    request.fields['category_id'] = categoryId;

    // Thumbnail
    request.files.add(
      await http.MultipartFile.fromPath('thumbnail', thumbnail.path),
    );

    // Videos
    for (var video in videos) {
      request.files.add(
        await http.MultipartFile.fromPath('videos[]', video.path),
      );
    }

    // Materials
    for (var material in materials) {
      request.files.add(
        await http.MultipartFile.fromPath('materials[]', material.path),
      );
    }

    // Send request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    print("DEBUG >> StatusCode: ${response.statusCode}");
    print("DEBUG >> Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 422) {

      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to create course: ${response.body}");
    }
  }



static Future<Map<String, dynamic>> updateProfile({
  String? fullName,
  String? bio,
  String? age,           
  String? specialization,
  String? filePath,       
}) async {
  try {
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception('please log in');
    }


    final uri = Uri.parse('${Api.baseURL}/update-profile');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });


    if (fullName != null && fullName.trim().isNotEmpty) {
      request.fields['full_name'] = fullName.trim();
    }
    if (bio != null && bio.trim().isNotEmpty) {
      request.fields['bio'] = bio.trim();
    }
    if (age != null && age.trim().isNotEmpty) {
      request.fields['age'] = age.trim(); 
    }
    if (specialization != null && specialization.trim().isNotEmpty) {
      request.fields['specialization'] = specialization.trim();
    }

    // ملف الـ CV (اختياري)
    if (filePath != null && filePath.isNotEmpty) {
      String ct = 'application/octet-stream';
      final p = filePath.toLowerCase();
      if (p.endsWith('.pdf')) {
        ct = 'application/pdf';
      } else if (p.endsWith('.doc')) {
        ct = 'application/msword';
      } else if (p.endsWith('.docx')) {
        ct = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'cv',
          filePath,
          contentType: MediaType.parse(ct),
        ),
      );
    }

    if (request.fields.isEmpty && request.files.isEmpty) {
      throw Exception('nothing to update');
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(' failed: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    throw Exception('error: $e');
  }
}

    static Future<Map<String, dynamic>> getCourseDetailsRaw(int id) async {
    final res = await Api.get(endPoint: '/view-course-details/$id'); //
    if (res['status'] == true && res['data'] != null && res['data']['course'] != null) {
      return Map<String, dynamic>.from(res['data']['course']);
    }
    throw Exception(res['message'] ?? 'Failed to load course details');
  }
static Future<Map<String, dynamic>> addToCourse({
  required int courseId,
  List<String>? videoPaths,
  List<String>? materialPaths,
}) async {
  if ((videoPaths == null || videoPaths.isEmpty) &&
      (materialPaths == null || materialPaths.isEmpty)) {
    throw Exception('no files to upload');
  }

  final token = await TokenStorage.getToken();
  if (token == null) throw Exception('please log in');

  final uri = Uri.parse('${Api.baseURL}/add-to-course/$courseId');
  final req = http.MultipartRequest('POST', uri);

  req.headers.addAll({
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  });

  // videos[] من المسارات
  for (final path in (videoPaths ?? const [])) {
    req.files.add(await http.MultipartFile.fromPath('videos[]', path));
  }

  // materials[] من المسارات
  for (final path in (materialPaths ?? const [])) {
    req.files.add(await http.MultipartFile.fromPath('materials[]', path));
  }

  final streamed = await req.send();
  final resp = await http.Response.fromStream(streamed);

  if (resp.statusCode < 200 || resp.statusCode >= 300) {
    throw Exception(' failed: ${resp.statusCode} - ${resp.body}');
  }
  return jsonDecode(resp.body) as Map<String, dynamic>;
}

static Future<Map<String, dynamic>> createQuiz({

  required int courseId,
  required String title,
  required String description,
  required List<Map<String, dynamic>> questions,
}) async {

  final res = await Api.post(
    endPoint: '/create-quiz',
    data: {
      'course_id': courseId,
      'title': title,
      'description': description,
      'questions': questions,
    },
  );
  return res;
}

static Future<List<Map<String, dynamic>>> getCourseQuizzes(int courseId) async {
  final res = await Api.get(endPoint: '/view-course-quizzes/$courseId');
  final list = (res['data'] != null && res['data']['quizzes'] is List)
      ? res['data']['quizzes']
      : (res['quizzes'] is List ? res['quizzes'] : []);
  return List<Map<String, dynamic>>.from(
    (list as List).map((e) => Map<String, dynamic>.from(e)),
  );
}


static Future<Map<String, dynamic>> getQuizDetails(int quizId) async {
  final res = await Api.get(endPoint: '/view-quiz-details/$quizId');
  if (res['data'] is Map && res['data']['quiz'] is Map) {
    return Map<String, dynamic>.from(res['data']['quiz']);
  }
  if (res['quiz'] is Map) {
    return Map<String, dynamic>.from(res['quiz']);
  }
  return Map<String, dynamic>.from(res);
}
static Future<Map<String, dynamic>> deleteCourse(int courseId) async {
  try {
    final res = await Api.post(
      endPoint: '/delete-course/$courseId',
      data: <String, dynamic>{}, 
    );
    return res;
  } catch (e) {
    throw Exception('Delete course failed: $e');
  }
}
}


