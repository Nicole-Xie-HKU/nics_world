class CouponModel {
  final String title;
  final String description;
  final String coupleId;
  final String createdBy;
  final bool used;

  CouponModel({
    required this.title,
    required this.description,
    required this.coupleId,
    required this.createdBy,
    required this.used,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'coupleId': coupleId,
      'createdBy': createdBy,
      'used': used,
    };
  }
}