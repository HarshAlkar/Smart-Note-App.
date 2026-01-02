class UserModel {
  final String name;
  final String email;
  final String college;
  final String role;
  final String studentId;
  final String? profilePhotoPath;
  final String lastUpdated;

  UserModel({
    required this.name,
    required this.email,
    required this.college,
    required this.role,
    required this.studentId,
    this.profilePhotoPath,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'college': college,
      'role': role,
      'studentId': studentId,
      'profilePhotoPath': profilePhotoPath,
      'lastUpdated': lastUpdated,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      college: map['college'] as String? ?? '',
      role: map['role'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      profilePhotoPath: map['profilePhotoPath'] as String?,
      lastUpdated: map['lastUpdated'] as String? ?? '',
    );
  }

  UserModel copy({
    String? name,
    String? email,
    String? college,
    String? role,
    String? studentId,
    String? profilePhotoPath,
    String? lastUpdated,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      college: college ?? this.college,
      role: role ?? this.role,
      studentId: studentId ?? this.studentId,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  bool get isComplete {
    return name.isNotEmpty &&
        email.isNotEmpty &&
        college.isNotEmpty &&
        role.isNotEmpty &&
        studentId.isNotEmpty;
  }
}

