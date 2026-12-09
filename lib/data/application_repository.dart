import '../models/application.dart';
import 'result.dart';

abstract class ApplicationRepository {
  Future<Result<List<Application>>> fetchAll({int page = 1, int limit = 20, String? search});
  Future<Result<Application>> fetchById(String id);
  Future<Result<Application>> create(Application application);
  Future<Result<Application>> update(Application application);
  Future<Result<void>> delete(String id);
}
