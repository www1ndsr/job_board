
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../models/application_model.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Получаем отклики через Provider.
    final applicationModel = context.watch<ApplicationModel>();
    final applications = applicationModel.applications;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          title: const Text('Мои отклики'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: scheme.primary,
            labelColor: scheme.primary,
            unselectedLabelColor: const Color(0xFF64748B),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            tabs: [
              Tab(text: 'Все (${applications.length})'),
              Tab(
                text: 'На рассмотрении (${applications.where(
                  (app) => app.status == 'отправлен' ||
                      app.status == 'просмотрен',
                ).length})',
              ),
              Tab(
                text: 'Интервью (${applications.where(
                  (app) => app.status == 'интервью',
                ).length})',
              ),
              Tab(
                text: 'Архив (${applications.where(
                  (app) => app.status == 'отказ',
                ).length})',
              ),
            ],
          ),
        ),

        body: Builder(
          builder: (context) {
            // Состояние загрузки.
            if (applicationModel.isLoading &&
                applications.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Состояние ошибки.
            if (applicationModel.error != null &&
                applications.isEmpty) {
              return Center(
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
                        'Не удалось загрузить отклики',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        applicationModel.error!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => applicationModel.load(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Повторить'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return TabBarView(
              children: [
                _buildApplicationList(
                  applications,
                  (app) => true,
                  theme,
                  scheme,
                ),
                _buildApplicationList(
                  applications,
                  (app) =>
                      app.status == 'отправлен' ||
                      app.status == 'просмотрен',
                  theme,
                  scheme,
                ),
                _buildApplicationList(
                  applications,
                  (app) => app.status == 'интервью',
                  theme,
                  scheme,
                ),
                _buildApplicationList(
                  applications,
                  (app) => app.status == 'отказ',
                  theme,
                  scheme,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Создание списка откликов с фильтрацией по статусу.
  Widget _buildApplicationList(
    List<Application> applications,
    bool Function(Application) filter,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    final filteredApplications = applications.where(filter).toList();

    if (filteredApplications.isEmpty) {
      return const Center(
        child: Text('Откликов пока нет'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filteredApplications.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = filteredApplications[index];

        final Color statusColor;
        final Color statusBg;
        final String statusText;

        switch (app.status) {
          case 'интервью':
            statusColor = const Color(0xFF16A34A);
            statusBg = const Color(0xFFDCFCE7);
            statusText = 'Приглашение на интервью';
          case 'отказ':
            statusColor = const Color(0xFF64748B);
            statusBg = const Color(0xFFF1F5F9);
            statusText = 'Архив / Отказ';
          case 'просмотрен':
            statusColor = const Color(0xFFD97706);
            statusBg = const Color(0xFFFEF3C7);
            statusText = 'Просмотрен';
          default:
            statusColor = const Color(0xFFD97706);
            statusBg = const Color(0xFFFEF3C7);
            statusText = 'На рассмотрении';
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.primary.withAlpha(20),
                      child: Text(
                        app.company.isNotEmpty
                            ? app.company[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.jobTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            app.company,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(
                  height: 1,
                  color: Color(0xFFEDF2F7),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
