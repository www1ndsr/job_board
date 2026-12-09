import 'package:flutter/foundation.dart';

import '../data/application_repository.dart';
import '../data/result.dart';
import 'application.dart';

class ApplicationModel extends ChangeNotifier {
  ApplicationModel(this._repository);

  final ApplicationRepository _repository;

  List<Application> _applications = [];
  int _page = 1;
  static const _limit = 20;
  String? _search;
  bool _hasMore = true;
  bool _loadingMore = false;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;
  bool isLoading = false;
  String? error;

  List<Application> get applications => List.unmodifiable(_applications);

  void loadIf(bool active) {
    if (active) load();
  }

  Application? byId(String id) {
    for (final application in _applications) {
      if (application.id == id) {
        return application;
      }
    }
    return null;
  }

  Future<void> load({String? search, bool resetSearch = false}) async {
    if (resetSearch || search != null) {
      _search = search?.isEmpty == true ? null : search;
    }
    _page = 1;
    _hasMore = true;
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _repository.fetchAll(
      page: _page,
      limit: _limit,
      search: _search,
    );

    switch (result) {
      case Ok(:final value):
        _applications = value;
        _hasMore = value.length == _limit;
        error = null;
      case Err(:final msg):
        _applications = [];
        error = msg;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loadingMore || isLoading || !_hasMore) return;
    _loadingMore = true;
    final result = await _repository.fetchAll(
      page: _page + 1,
      limit: _limit,
      search: _search,
    );
    _loadingMore = false;
    switch (result) {
      case Ok(:final value):
        _page++;
        _applications = [..._applications, ...value];
        _hasMore = value.length == _limit;
      case Err(:final msg):
        error = msg;
    }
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
