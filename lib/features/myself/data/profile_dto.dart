class UserProfileDto {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String dob;
  final String? avatar;
  final String role;
  final String status;
  final String tierName;

  UserProfileDto({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.dob,
    this.avatar,
    required this.role,
    required this.status,
    required this.tierName,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      id: json["id"],
      name: json["name"] ?? "",
      email: json["email"] ?? "",
      phone: json["phone"] ?? "",
      gender: json["gender"] ?? "",
      dob: json["dob"] ?? "",
      avatar: json["avatar"],
      role: json["role"] ?? "",
      status: json["status"] ?? "",
      tierName: json["userTier"]?["tierName"] ?? "",
    );
  }
}
