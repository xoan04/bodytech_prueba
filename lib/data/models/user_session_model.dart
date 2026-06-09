import 'package:bodytech/domain/entities/user_session.dart';

class UserSessionModel extends UserSession {
  const UserSessionModel({
    required super.uid,
    required super.email,
  });

  factory UserSessionModel.fromJson(Map<String, dynamic> json) {
    return UserSessionModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
      };

  factory UserSessionModel.fromEntity(UserSession session) {
    return UserSessionModel(uid: session.uid, email: session.email);
  }
}
