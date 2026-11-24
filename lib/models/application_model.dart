import 'package:flutter/foundation.dart';

import '../data/application_repository.dart';
import '../data/result.dart';
import 'application.dart';

class ApplicationModel extends ChangeNotifier {
  ApplicationModel(this._repository);

  final ApplicationRepository _repository;

  List<Application> _applications = [];
  bool isLoading = false;
  String? error;

  List<Application> get applications => List.unmodifiable(_applications);

  Application? byId(String id) {
    for (final application in _applications) {
      if (application.id == id) {
        return application;
      }
    }
    return null;
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _repository.fetchAll();

    switch (result) {
      case Ok(:final value):
        _applications = value;
        error = null;
      case Err(:final msg):
        _applications = [];
        error = msg;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<String?> add(Application application) async {
    switch (await _repository.create(application)) {
      case Ok(:final value):
        _applications = [..._applications, value];
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }

  Future<String?> update(Application application) async {
    switch (await _repository.update(application)) {
      case Ok(:final value):
        _applications = [
          for (final item in _applications)
            if (item.id == value.id) value else item,
        ];
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }

  Future<String?> remove(String id) async {
    switch (await _repository.delete(id)) {
      case Ok():
        _applications = _applications
            .where((application) => application.id != id)
            .toList();
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }
}
