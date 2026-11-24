import '../models/job_post.dart';
import '../models/application.dart';
import 'result.dart';

abstract class JobRepository {
  // Получение всех вакансий
  Future<Result<List<JobPost>>> getJobs();

  // Получение одной вакансии по ID
  Future<Result<JobPost>> getJobById(String id);

  // Создание вакансии
  Future<Result<void>> createJob(JobPost job);

  // Обновление вакансии
  Future<Result<void>> updateJob(JobPost job);

  // Удаление вакансии
  Future<Result<void>> deleteJob(String id);

  // Получение всех откликов
  Future<Result<List<Application>>> getApplications();

  // Создание отклика
  Future<Result<void>> createApplication(Application application);

  // Обновление отклика
  Future<Result<void>> updateApplication(Application application);

  // Удаление отклика
  Future<Result<void>> deleteApplication(String id);
}
