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

  factory Application.fromJson(Map<String, dynamic> json) => Application(
    id: json['id'].toString(),
    jobPostId: (json['job_post_id'] ?? json['jobPostId']).toString(),
    jobTitle: json['job_title'] as String? ?? json['jobTitle'] as String? ?? '',
    company: json['company'] as String? ?? '',
    cvUrl: (json['cv_url'] ?? json['cvUrl'] ?? '') as String,
    message: json['message'] as String? ?? '',
    status: json['status'] as String? ?? 'отправлен',
    applicantName:
        json['applicant_name'] as String? ??
        json['applicantName'] as String? ??
        '',
    applicantEmail:
        json['applicant_email'] as String? ??
        json['applicantEmail'] as String? ??
        '',
    applicantPhone:
        json['applicant_phone'] as String? ??
        json['applicantPhone'] as String? ??
        '',
  );

  Map<String, dynamic> toJson() => {
    'job_post_id': jobPostId,
    'job_title': jobTitle,
    'company': company,
    'cv_url': cvUrl,
    'message': message,
    'status': status,
    'applicant_name': applicantName,
    'applicant_email': applicantEmail,
    'applicant_phone': applicantPhone,
  };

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
