class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? coupleId;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.coupleId,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'coupleId': coupleId,
    };
  }
}