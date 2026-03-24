import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:kuikwit/core/utils/helper_functions.dart';
import 'dart:convert';

class MediaUploadHelper {
  static Future<String?> uploadMediaFile(XFile file, String type) async {
    try {
      final token = await HelperFunctions.getAccessToken();
      final refreshToken = await HelperFunctions.getRefreshToken();

      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://app.kuikwit.com:8081/graphql'),
      );

      // Add headers
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add cookies
      final List<String> cookies = [];
      if (token != null) {
        cookies.add('access-token=$token');
      }
      if (refreshToken != null) {
        cookies.add('refresh-token=$refreshToken');
      }
      if (cookies.isNotEmpty) {
        request.headers['Cookie'] = cookies.join('; ');
      }

      request.headers['Origin'] = 'https://app.kuikwit.com';
      request.headers['Referer'] = 'https://app.kuikwit.com/';

      // Add file
      final multipartFile = await http.MultipartFile.fromPath(
        '0',
        file.path,
        filename: file.name,
      );
      request.files.add(multipartFile);

      // Determine mutation based on media type
      String mutationName = 'uploadImage';
      if (type == 'video') {
        mutationName = 'uploadVideo';
      } else if (type == 'audio') {
        mutationName = 'uploadAudio';
      }

      // Add GraphQL query and variables
      final query = '''
        mutation (\$file: Upload!) {
          $mutationName(file: \$file) {
            result
            success
            error
          }
        }
      ''';

      final variables = {};

      // Add operations map (GraphQL multipart request spec)
      final operations = jsonEncode({
        'query': query,
        'variables': variables,
      });
      request.fields['operations'] = operations;

      // Add map (GraphQL multipart request spec)
      final map = jsonEncode({
        '0': ['variables.file'],
      });
      request.fields['map'] = map;

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final uploadData = responseData['data']?[mutationName];

        if (uploadData != null) {
          // Handle success field
          bool success = false;
          if (uploadData['success'] != null) {
            if (uploadData['success'] is bool) {
              success = uploadData['success'] as bool;
            } else if (uploadData['success'] is int) {
              success = (uploadData['success'] as int) == 1;
            } else if (uploadData['success'] is String) {
              success = uploadData['success'].toString().toLowerCase() == 'true' ||
                  uploadData['success'].toString() == '1';
            }
          }

          if (success) {
            final result = uploadData['result'];
            if (result != null) {
              // The result might be a JSON string or direct URL
              try {
                final resultData = jsonDecode(result);
                return resultData['url'] ?? resultData['file'] ?? result.toString();
              } catch (e) {
                return result.toString();
              }
            }
          } else {
            throw Exception(uploadData['error'] ?? 'Failed to upload media');
          }
        }
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } catch (e) {
      // If upload fails, we can still try to send with local file path
      // or return null to indicate failure
      return null;
    }
    return null;
  }
}
