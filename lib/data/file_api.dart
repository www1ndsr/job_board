import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_message.dart';
import 'result.dart';
import 'token_store.dart';

class FileApi {
  FileApi(this.baseUrl, this.tokens, {this.onUnauthorized});

  final String baseUrl;
  final TokenStore tokens;
  final void Function()? onUnauthorized;

  Future<Result<String>> uploadPdf(PlatformFile file) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/files'),
      );
      request.headers['Authorization'] = 'Bearer ${await tokens.read() ?? ''}';
      final bytes = await file.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: file.name,
          contentType: MediaType('application', 'pdf'),
        ),
      );
      final streamed = await request.send().timeout(const Duration(seconds: 8));
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 401) {
        await tokens.clear();
        onUnauthorized?.call();
        return const Err('Сессия истекла — войдите снова');
      }
      if (response.statusCode != 201) return Err(apiMessage(response));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Ok(data['url'] as String);
    } on SocketException {
      return const Err('Нет сети — повторите попытку');
    } on TimeoutException {
      return const Err('Сервер не отвечает');
    } on FormatException {
      return const Err('Ответ не тот, что обещан');
    } on TypeError {
      return const Err('Ответ не тот, что обещан');
    }
  }
}
