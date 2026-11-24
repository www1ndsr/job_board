
import '../models/job_post.dart';
import 'result.dart';

abstract class JobRepository {
  Future<Result<List<JobPost>>> fetchAll();
  Future<Result<JobPost>> fetchById(String id);
  Future<Result<JobPost>> create(JobPost job);
  Future<Result<JobPost>> update(JobPost job);
  Future<Result<void>> delete(String id);
}
