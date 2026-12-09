import 'package:flutter/foundation.dart';

import '../data/job_repository.dart';
import '../data/result.dart';
import 'job_post.dart';

class JobModel extends ChangeNotifier {
  JobModel(this._repository);

  final JobRepository _repository;

  List<JobPost> _jobs = [];
  int _page = 1;
  static const _limit = 20;
  String? _search;
  bool _hasMore = true;
  bool _loadingMore = false;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;
  bool isLoading = false;
  String? error;

  List<JobPost> get jobs => List.unmodifiable(_jobs);

  void loadIf(bool active) {
    if (active) load();
  }

  JobPost? byId(String id) {
    for (final job in _jobs) {
      if (job.id == id) {
        return job;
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
        _jobs = value;
        _hasMore = value.length == _limit;
        error = null;

      case Err(:final msg):
        _jobs = [];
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
        _jobs = [..._jobs, ...value];
        _hasMore = value.length == _limit;
      case Err(:final msg):
        error = msg;
    }
    notifyListeners();
  }

  Future<String?> add(JobPost job) async {
    switch (await _repository.create(job)) {
      case Ok(:final value):
        _jobs = [..._jobs, value];
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }

  Future<String?> update(JobPost job) async {
    switch (await _repository.update(job)) {
      case Ok(:final value):
        _jobs = [
          for (final item in _jobs)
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
        _jobs = _jobs.where((job) => job.id != id).toList();
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }
}
