class Application {
  final String id;
  final String jobPostId;
  final String jobTitle;
  final String company;
  final String cvUrl;
  final String message;
  final String status;

  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;

  const Application({
    required this.id,
    required this.jobPostId,
    required this.jobTitle,
    required this.company,
    required this.cvUrl,
    required this.message,
    required this.status,
    this.applicantName = '',
    this.applicantEmail = '',
    this.applicantPhone = '',
  });

  Application copyWith({
    String? id,
    String? status,
    String? applicantName,
    String? applicantEmail,
    String? applicantPhone,
  }) {
    return Application(
      id: id ?? this.id,
      jobPostId: jobPostId,
      jobTitle: jobTitle,
      company: company,
      cvUrl: cvUrl,
      message: message,
      status: status ?? this.status,
      applicantName: applicantName ?? this.applicantName,
      applicantEmail: applicantEmail ?? this.applicantEmail,
      applicantPhone: applicantPhone ?? this.applicantPhone,
    );
  }
}
