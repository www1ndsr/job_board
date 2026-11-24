class Application {
  final String id;
  final String jobPostId;
  final String jobTitle;
  final String company;
  final String cvUrl;
  final String message;
  final String status;

  const Application({
    required this.id,
    required this.jobPostId,
    required this.jobTitle,
    required this.company,
    required this.cvUrl,
    required this.message,
    required this.status,
  });

  Application copyWith({String? id}) {
  return Application(
    id: id ?? this.id,
    jobPostId: jobPostId,
    jobTitle: jobTitle,
    company: company,
    cvUrl: cvUrl,
    message: message,
    status: status,
  );
}
}