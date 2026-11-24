
import '../models/job_post.dart';
import 'job_repository.dart';
import 'mock_data.dart';
import 'result.dart';

class MockJobRepository implements JobRepository {
  final List<JobPost> _jobs = List.of(mockJobPosts);

  int _nextId = 7;

  bool simulateError = false;

  static const _latency = Duration(milliseconds: 800);
  static const _errorMessage =
      'Сервер не отвечает — повторите попытку';

  @override
  Future<Result<List<JobPost>>> fetchAll() async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    return Ok(List.of(_jobs));
  }

  @override
  Future<Result<JobPost>> fetchById(String id) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index = _jobs.indexWhere((job) => job.id == id);

    if (index == -1) {
      return const Err('Вакансия не существует');
    }

    return Ok(_jobs[index]);
  }

  @override
  Future<Result<JobPost>> create(JobPost job) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final createdJob = job.copyWith(id: '${_nextId++}');

    _jobs.add(createdJob);

    return Ok(createdJob);
  }

  @override
  Future<Result<JobPost>> update(JobPost job) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index = _jobs.indexWhere((item) => item.id == job.id);

    if (index == -1) {
      return const Err('Вакансия не существует');
    }

    _jobs[index] = job;

    return Ok(job);
  }

  @override
  Future<Result<void>> delete(String id) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index = _jobs.indexWhere((job) => job.id == id);

    if (index == -1) {
      return const Err('Вакансия не существует');
    }

    _jobs.removeAt(index);

    return const Ok<void>(null);
  }
}
