import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../data/file_api.dart';
import '../data/result.dart';
import '../models/application.dart';
import '../models/application_model.dart';
import '../models/job_model.dart';

class ApplyFormScreen extends StatefulWidget {
  const ApplyFormScreen({super.key, this.jobId});

  final String? jobId;

  @override
  State<ApplyFormScreen> createState() => _ApplyFormScreenState();
}

class _ApplyFormScreenState extends State<ApplyFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _coverLetterController = TextEditingController();

  String? _selectedJobId;
  PlatformFile? _selectedCv;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedJobId = widget.jobId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCv == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Прикрепите PDF-резюме')));
      return;
    }

    final jobModel = context.read<JobModel>();
    final applicationModel = context.read<ApplicationModel>();

    final job = _selectedJobId == null ? null : jobModel.byId(_selectedJobId!);

    if (job == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Выберите вакансию')));
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final upload = await context.read<FileApi>().uploadPdf(_selectedCv!);
    if (!mounted) return;
    if (upload case Err(:final msg)) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    final cvUrl = (upload as Ok<String>).value;
    final application = Application(
      id: '',
      jobPostId: job.id,
      jobTitle: job.title,
      company: job.company,
      cvUrl: cvUrl,
      message: _coverLetterController.text.trim(),
      status: 'отправлен',
      applicantName: _nameController.text.trim(),
      applicantEmail: _emailController.text.trim(),
      applicantPhone: _phoneController.text.trim(),
    );

    final error = await applicationModel.add(application);

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Отклик успешно отправлен!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jobModel = context.watch<JobModel>();

    final availableJobId = jobModel.jobs.any((job) => job.id == _selectedJobId)
        ? _selectedJobId
        : null;
    final hasJobs = jobModel.jobs.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Подача отклика')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Заполните анкету для отклика',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Укажите вакансию и заполните свои контактные данные.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),

              // Выбор вакансии.
              // Выбор вакансии.
              if (jobModel.isLoading && !hasJobs)
                const Center(child: CircularProgressIndicator())
              else if (jobModel.error != null && !hasJobs)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Не удалось загрузить вакансии',
                      style: TextStyle(color: Colors.red[700]),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => jobModel.load(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                )
              else if (!hasJobs)
                const Text('Нет доступных вакансий')
              else
                DropdownButtonFormField<String>(
                  value: availableJobId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Выберите вакансию *',
                    prefixIcon: const Icon(Icons.work_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: jobModel.jobs.map((job) {
                    return DropdownMenuItem<String>(
                      value: job.id,
                      child: Text(
                        '${job.title} — ${job.company}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _selectedJobId = value;
                          });
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Выберите вакансию';
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _pickCv,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(_selectedCv?.name ?? 'Прикрепить PDF-резюме *'),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Имя и Фамилия *',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Укажите ваше имя и фамилию';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Контактный Email *',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите email';
                  }
                  if (!value.contains('@')) {
                    return 'Введите корректный email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Номер телефона *',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите номер телефона';
                  }
                  if (value.trim().length < 8) {
                    return 'Номер телефона слишком короткий';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _coverLetterController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Сопроводительное письмо *',
                  alignLabelWithHint: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description_outlined),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Напишите сопроводительное письмо';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submitForm,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _isSubmitting ? 'Отправка...' : 'Отправить отклик',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickCv() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (!mounted || files.isEmpty) return;
    final file = files.single;
    final size = await file.length();
    if (!mounted) return;
    if (size == null || size > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF должен быть не больше 5 МБ')),
      );
      return;
    }
    setState(() => _selectedCv = file);
  }
}
