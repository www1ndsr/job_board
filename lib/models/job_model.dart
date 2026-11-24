import 'package:flutter/foundation.dart';

import '../data/job_repository.dart';
import '../data/result.dart';
import 'job_post.dart';

class JobModel extends ChangeNotifier {
  JobModel(this._repository);

  final JobRepository _repository;

  List<JobPost> _jobs = [];
  bool isLoading = false;
  String? error;

  List<JobPost> get jobs => List.unmodifiable(_jobs);

  JobPost? byId(String id) {
    for (final job in _jobs) {
      if (job.id == id) {
        return job;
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
        _jobs = value;
        error = null;

      case Err(:final msg):
        _jobs = [];
        error = msg;
    }

    isLoading = false;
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
