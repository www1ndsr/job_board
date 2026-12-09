class JobPost {
  final String id;
  final String title;
  final String company;
  final String salaryRange;
  final List<String> techStack;
  final String schedule;
  final String description;

  const JobPost({
    required this.id,
    required this.title,
    required this.company,
    required this.salaryRange,
    required this.techStack,
    required this.schedule,
    required this.description,
  });

  factory JobPost.fromJson(Map<String, dynamic> json) => JobPost(
    id: json['id'].toString(),
    title: json['title'] as String,
    company: json['company'] as String? ?? '',
    salaryRange: (json['salary_range'] ?? json['salaryRange'] ?? '') as String,
    techStack: ((json['tech_stack'] ?? json['techStack']) as List? ?? const [])
        .cast<String>(),
    schedule: json['schedule'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'company': company,
    'salary_range': salaryRange,
    'tech_stack': techStack,
    'schedule': schedule,
    'description': description,
  };

  JobPost copyWith({String? id}) {
    return JobPost(
      id: id ?? this.id,
      title: title,
      company: company,
      salaryRange: salaryRange,
      techStack: techStack,
      schedule: schedule,
      description: description,
    );
  }
}
