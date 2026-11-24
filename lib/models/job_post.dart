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
