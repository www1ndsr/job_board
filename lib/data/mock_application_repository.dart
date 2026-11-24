
import '../models/application.dart';
import 'application_repository.dart';
import 'mock_data.dart';
import 'result.dart';

class MockApplicationRepository implements ApplicationRepository {
  final List<Application> _applications = List.of(mockApplications);

  int _nextId = 5;

  bool simulateError = false;

  static const _latency = Duration(milliseconds: 800);
  static const _errorMessage =
      'Сервер не отвечает — повторите попытку';

  @override
  Future<Result<List<Application>>> fetchAll() async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    return Ok(List.of(_applications));
  }

  @override
  Future<Result<Application>> fetchById(String id) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index =
        _applications.indexWhere((application) => application.id == id);

    if (index == -1) {
      return const Err('Отклик не существует');
    }

    return Ok(_applications[index]);
  }

  @override
  Future<Result<Application>> create(Application application) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final createdApplication =
        application.copyWith(id: 'app_${_nextId++}');

    _applications.add(createdApplication);

    return Ok(createdApplication);
  }

  @override
  Future<Result<Application>> update(Application application) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index = _applications.indexWhere(
      (item) => item.id == application.id,
    );

    if (index == -1) {
      return const Err('Отклик не существует');
    }

    _applications[index] = application;

    return Ok(application);
  }

  @override
  Future<Result<void>> delete(String id) async {
    await Future.delayed(_latency);

    if (simulateError) {
      return const Err(_errorMessage);
    }

    final index =
        _applications.indexWhere((application) => application.id == id);

    if (index == -1) {
      return const Err('Отклик не существует');
    }

    _applications.removeAt(index);

    return const Ok<void>(null);
  }
}
