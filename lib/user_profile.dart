class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.city,
    required this.about,
  });

  final String name;
  final String email;
  final String city;
  final String about;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'city': city,
      'about': about,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      city: json['city'] as String? ?? '',
      about: json['about'] as String? ?? '',
    );
  }
}

class UserSession {
  const UserSession({required this.isAuthorized, this.profile});

  final bool isAuthorized;
  final UserProfile? profile;

  UserSession copyWith({bool? isAuthorized, UserProfile? profile}) {
    return UserSession(
      isAuthorized: isAuthorized ?? this.isAuthorized,
      profile: profile ?? this.profile,
    );
  }
}
