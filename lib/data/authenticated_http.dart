import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_message.dart';
import 'result.dart';
import 'token_store.dart';

class AuthenticatedHttp {
  AuthenticatedHttp(this.baseUrl, this.tokens, {this.onUnauthorized});

  final String baseUrl;
  final TokenStore tokens;
  final void Function()? onUnauthorized;
  static const _timeout = Duration(seconds: 8);

  Future<Result<T>> send<T>({
    required String method,
    required String path,
    Object? body,
    required int successStatus,
    required T Function(http.Response response) parse,
  }) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await tokens.read() ?? ''}',
      };
      final uri = Uri.parse('$baseUrl$path');
      final encoded = body == null ? null : jsonEncode(body);
      final response = switch (method) {
        'GET' => await http.get(uri, headers: headers).timeout(_timeout),
        'POST' =>
          await http
              .post(uri, headers: headers, body: encoded)
              .timeout(_timeout),
        'PUT' =>
          await http
              .put(uri, headers: headers, body: encoded)
              .timeout(_timeout),
        'DELETE' => await http.delete(uri, headers: headers).timeout(_timeout),
        _ => throw ArgumentError.value(method, 'method'),
      };

      if (response.statusCode == 401) {
        await tokens.clear();
        onUnauthorized?.call();
        return const Err('Сессия истекла — войдите снова');
      }
      if (response.statusCode != successStatus) {
        return Err(apiMessage(response));
      }
      return Ok(parse(response));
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
