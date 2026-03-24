import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/utils/helper_functions.dart';

class ProfileImageService {
  Future<String?> uploadImage(File file, String agentId) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://app.kuikwit.com:8081/graphql'),
    );

    final token = await HelperFunctions.getAccessToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(
      await http.MultipartFile.fromPath('0', file.path),
    );

    request.fields['operations'] = jsonEncode({
      'query': '''
        mutation (\$file: Upload!, \$agentId: ID!) {
          profileUpload(file: \$file, agentId: \$agentId) {
            result
            success
          }
        }
      ''',
      'variables': {'agentId': agentId},
    });

    request.fields['map'] = jsonEncode({
      '0': ['variables.file']
    });

    final response =
    await http.Response.fromStream(await request.send());

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final upload = data['data']?['profileUpload'];
      if (upload?['success'] == true || upload?['success'] == 1) {
        return upload['result'];
      }
    }

    return null;
  }
}
