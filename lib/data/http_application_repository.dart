import 'dart:convert';

import '../models/application.dart';
import 'application_repository.dart';
import 'authenticated_http.dart';
import 'result.dart';
import 'token_store.dart';

class HttpApplicationRepository implements ApplicationRepository {
  HttpApplicationRepository(
    String baseUrl,
    TokenStore tokens, {
    void Function()? onUnauthorized,
  }) : _http = AuthenticatedHttp(
         baseUrl,
         tokens,
         onUnauthorized: onUnauthorized,
       );

  final AuthenticatedHttp _http;

  @override
  Future<Result<List<Application>>> fetchAll({
    int page = 1,
    int limit = 20,
    String? search,
  }) {
    final query = <String, String>{'page': '$page', 'limit': '$limit'};
    if (search != null && search.isNotEmpty) query['search'] = search;
    final path = Uri(path: '/applications', queryParameters: query).toString();
    return _http.send(
      method: 'GET',
      path: path,
      successStatus: 200,
      parse: (response) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return (data['items'] as List)
            .map((item) => Application.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  @override
  Future<Result<Application>> fetchById(String id) => _http.send(
    method: 'GET',
    path: '/applications/$id',
    successStatus: 200,
    parse: (response) =>
        Application.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<Application>> create(Application application) => _http.send(
    method: 'POST',
    path: '/applications',
    body: application.toJson(),
    successStatus: 201,
    parse: (response) =>
        Application.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<Application>> update(Application application) => _http.send(
    method: 'PUT',
    path: '/applications/${application.id}',
    body: application.toJson(),
    successStatus: 200,
    parse: (response) =>
        Application.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<void>> delete(String id) => _http.send<void>(
    method: 'DELETE',
    path: '/applications/$id',
    successStatus: 204,
    parse: (_) {},
  );
}
