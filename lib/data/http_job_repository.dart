import 'dart:convert';

import '../models/job_post.dart';
import 'authenticated_http.dart';
import 'job_repository.dart';
import 'result.dart';
import 'token_store.dart';

class HttpJobRepository implements JobRepository {
  HttpJobRepository(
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
  Future<Result<List<JobPost>>> fetchAll({
    int page = 1,
    int limit = 20,
    String? search,
  }) {
    final query = <String, String>{'page': '$page', 'limit': '$limit'};
    if (search != null && search.isNotEmpty) query['search'] = search;
    final path = Uri(path: '/jobs', queryParameters: query).toString();
    return _http.send(
      method: 'GET',
      path: path,
      successStatus: 200,
      parse: (response) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return (data['items'] as List)
            .map((item) => JobPost.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  @override
  Future<Result<JobPost>> fetchById(String id) => _http.send(
    method: 'GET',
    path: '/jobs/$id',
    successStatus: 200,
    parse: (response) =>
        JobPost.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<JobPost>> create(JobPost job) => _http.send(
    method: 'POST',
    path: '/jobs',
    body: job.toJson(),
    successStatus: 201,
    parse: (response) =>
        JobPost.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<JobPost>> update(JobPost job) => _http.send(
    method: 'PUT',
    path: '/jobs/${job.id}',
    body: job.toJson(),
    successStatus: 200,
    parse: (response) =>
        JobPost.fromJson(jsonDecode(response.body) as Map<String, dynamic>),
  );

  @override
  Future<Result<void>> delete(String id) => _http.send<void>(
    method: 'DELETE',
    path: '/jobs/$id',
    successStatus: 204,
    parse: (_) {},
  );
}
