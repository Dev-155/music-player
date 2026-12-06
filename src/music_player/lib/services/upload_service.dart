import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Update this URL if your backend runs at a different address.
const String backendBaseUrl = 'http://127.0.0.1:5000';
const int maxUploadBytes = 20 * 1024 * 1024;

class UploadService {
  static Future<void> uploadTrack(
    Uint8List bytes,
    String filename, {
    required int ownerId,
    required String visibility,
    String? title,
    String? genre,
  }) async {
    final uri = Uri.parse('$backendBaseUrl/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['title'] = title ?? filename.replaceAll('.mp3', '')
      ..fields['owner_id'] = ownerId.toString()
      ..fields['visibility'] = visibility;

    if (genre != null) {
      request.fields['genre'] = genre;
    }

    final multipartFile = http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
    );

    request.files.add(multipartFile);

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 400) {
      final message = _errorMessage(response);
      throw Exception(
        'Upload failed (${response.statusCode}): $message',
      );
    }
  }

  static Future<List<Map<String, dynamic>>> fetchTracks({
    String? scope,
    int? userId,
  }) async {
    final uri = Uri.parse('$backendBaseUrl/tracks').replace(
      queryParameters: {
        if (scope != null) 'scope': scope,
        if (userId != null) 'user_id': userId.toString(),
      },
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to fetch tracks: ${response.statusCode}');
    }
  }

  static Future<void> deleteTrack(int id) async {
    final uri = Uri.parse('$backendBaseUrl/tracks/$id');
    final response = await http.delete(uri);
    if (response.statusCode >= 400) {
      throw Exception('Failed to delete track: ${response.statusCode}');
    }
  }

  static String _errorMessage(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['error'] as String? ?? response.body;
    } catch (_) {
      return response.reasonPhrase ?? response.body;
    }
  }
}
