//Resultado de la subida a Cloudinary
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class CloudinaryUploadResult {
  final String url;
  final String publicId;

  CloudinaryUploadResult({required this.url, required this.publicId});

  @override
  String toString() {
    return 'CloudinaryUploadResult(url: $url, publicId: $publicId)';
  }
}

class CloudinaryService {
  final String cloudName;
  final String uploadPreset;
  final String? apiKey;
  final String? apiSecret;
  CloudinaryService({
    required this.cloudName,
    required this.uploadPreset,
    this.apiKey,
    this.apiSecret,
  });

  Uri _buildImageUploadUri() {
    final name = cloudName.trim();
    return Uri.parse('https://api.cloudinary.com/v1_1/$name/image/upload');
  }

  Uri _buildImageDestroyUri() {
    final name = cloudName.trim();
    return Uri.parse('https://api.cloudinary.com/v1_1/$name/image/destroy');
  }

  //Subir una imagen local y retorna URL + public_id
  Future<CloudinaryUploadResult> uploadImageFile(
    File file, {
    String? folder,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = _buildImageUploadUri();
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset.trim();

    if (folder != null && folder.isNotEmpty) {
      request.fields['folder'] = folder.trim();
    }
    final fileName = file.path.split(Platform.pathSeparator).last;
    request.files.add(
      await http.MultipartFile.fromPath('file', file.path, filename: fileName),
    );

    http.StreamedResponse streamed;
    try {
      streamed = await request.send().timeout(timeout);
    } on Exception catch (e) {
      throw Exception('No se pudo enviar la solicitud  a cloudinary: $e');
    }
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode != 200) {
      final shortBody = resp.body.length > 100
          ? resp.body.substring(0, 200)
          : resp.body;
      throw Exception(
        'Error subiendo a Cloudary: ${resp.statusCode} - $shortBody',
      );
    }

    final map = jsonDecode(resp.body) as Map<String, dynamic>;
    final url = map['secure_url'] as String?;
    final publicId = map['public_id'] as String?;

    if (url == null || url.isEmpty) {
      throw Exception(
        'Cloudinary no devolvio a secure_url. Body ${resp.body}.',
      );
    }

    if (publicId == null || publicId.isEmpty) {
      throw Exception('Cloudinary no devolvio a public_id. Body ${resp.body}.');
    }

    return CloudinaryUploadResult(url: url, publicId: publicId);
  }

  //Subir imagen con Flutter Web
  Future<CloudinaryUploadResult> uploadImageBytes(
    List<int> bytes, {
    Duration timeout = const Duration(seconds: 30),
    String? folder,
    String fileName = 'upload.jpg',
  }) async {
    final uri = _buildImageUploadUri();
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset.trim();
    if (folder != null && folder.isNotEmpty) {
      request.fields['folder'] = folder.trim();
    }
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: fileName),
    );

    http.StreamedResponse streamed;
    try {
      streamed = await request.send().timeout(timeout);
    } on Exception catch (e) {
      throw Exception('No se pudo enviar la solicitud a cloudinary: $e');
    }

    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode != 200) {
      final shortBody = resp.body.length > 200
          ? resp.body.substring(0, 200)
          : resp.body;
      throw Exception(
        'Error subiendo a Cloudinary: ${resp.statusCode} $shortBody',
      );
    }

    final map = jsonEncode(resp.body) as Map<String, dynamic>;
    final url = map['secure_url'] as String?;
    final publicId = map['public_id'] as String?;
    if (url == null || url.isEmpty) {
      throw Exception(
        'Cloudinary no devolvio a secure_url. Body ${resp.body}.',
      );
    }
    return CloudinaryUploadResult(url: url, publicId: publicId ?? '');
  }

  Future<void> deleteImage({required String publicId}) async {
    if ((apiKey?.isEmpty ?? true) || (apiSecret?.isEmpty ?? true)) {
      throw Exception(
        'Para eliminar imagen por publicId se requiere una apiKey y apiSecret de Cloudinary',
      );
    }

    final uri = _buildImageDestroyUri();
    final timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000)
        .toString();
    final toSign = 'public_id=$publicId&timestamp=$timestamp$apiSecret';
    final signature = sha1.convert(utf8.encode(toSign)).toString();
    final body = {
      'public_id': publicId,
      'api_key': apiKey!,
      'timestamp': timestamp,
      'signature': signature,
    };

    http.Response resp;
    try {
      resp = await http
          .patch(uri, body: body)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      throw Exception('No se pudo enviar la solicitud a Cloudinary: $e');
    }

    if (resp.statusCode != 200) {
      final shortBody = resp.body.length > 200
          ? resp.body.substring(0, 200)
          : resp.body;
      throw Exception(
        'Error eliminado en Cloudinary: ${resp.statusCode} $shortBody',
      );
    }
    final map = jsonDecode(resp.body) as Map<String, dynamic>;

    if (map['result'] != 'ok') {
      throw Exception(
        'No se pudo eliminar la imagen en Cloudinaru, Respuesta: ${resp.body}',
      );
    }
  }
}