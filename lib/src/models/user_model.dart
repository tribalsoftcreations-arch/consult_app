class UserModel {
  final String uid;
  final String email;
  final String? fullName;
  final String? phone;
  final String? location;
  final String? skills;
  final bool? activate;
  final int? applied;
  final int? interviews;
  final int? saved;

  UserModel({
    required this.uid,
    required this.email,
    this.fullName,
    this.phone,
    this.location,
    this.skills,
    this.activate,
    this.applied,
    this.interviews,
    this.saved
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullname'],
      phone: data['phone'],
      location: data['location'],
      skills: data['skills'],
      activate: data['activated'],
      applied: data['myjobs'],
      interviews: data['interviews'],
      saved: data['saved']
    );
  }
}
