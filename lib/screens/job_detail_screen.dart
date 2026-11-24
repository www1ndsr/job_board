
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job_model.dart';

import 'package:go_router/go_router.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Получаем состояние вакансий через Provider.
    final jobModel = context.watch<JobModel>();

    // Ищем нужную вакансию по ID.
    final job = jobModel.byId(jobId);

    // Состояние загрузки.
    if (jobModel.isLoading && jobModel.jobs.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Детали вакансии'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Состояние ошибки.
    if (jobModel.error != null && jobModel.jobs.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Детали вакансии'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Не удалось загрузить вакансию',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  jobModel.error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => jobModel.load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Вакансия с таким ID не найдена.
    if (job == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Детали вакансии'),
        ),
        body: const Center(
          child: Text('Вакансия не найдена'),
        ),
      );
    }

    // Основной экран с информацией о вакансии.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: const Text('Детали вакансии'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Шапка компании и должности.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: scheme.primary.withAlpha(25),
                      child: Text(
                        job.company[0].toUpperCase(),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      job.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${job.company} • ${job.schedule}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        job.salaryRange,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Стек технологий.
            Text(
              'Стек технологий',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: job.techStack.map((tech) {
                return Chip(
                  label: Text(tech),
                  backgroundColor: scheme.surfaceContainerHighest,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Описание вакансии.
            Text(
              'Описание и требования',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              job.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Опыт работы с версионированием кода (Git)\n'
              '• Понимание базовых принципов OOP и Clean Code\n'
              '• Готовность уделять от 20 часов в неделю\n'
              '• Желание развиваться в команде под руководством ментора',
              style: TextStyle(
                height: 1.6,
                color: Color(0xFF4A5568),
              ),
            ),

            const SizedBox(height: 32),

            // Кнопка отклика.
            FilledButton.icon(
              onPressed: () {
                context.push(
                  '/apply',
                  extra: job.id,
                );
              },
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Откликнуться на вакансию'),
            )
          ],
        ),
      ),
    );
  }
}
