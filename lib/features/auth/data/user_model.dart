class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'donor' | 'ngo' | 'volunteer'
  final String? phone;
  final String? address;
  final String? ngoStatus; // 'pending' | 'verified' | 'rejected'
  final String? registrationNumber;
  final String? certPhotoPath;
  final String? cnicPhotoPath;
  final int createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.address,
    this.ngoStatus,
    this.registrationNumber,
    this.certPhotoPath,
    this.cnicPhotoPath,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      ngoStatus: map['ngo_status'] as String?,
      registrationNumber: map['registration_number'] as String?,
      certPhotoPath: map['cert_photo_path'] as String?,
      cnicPhotoPath: map['cnic_photo_path'] as String?,
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, dynamic> toMap(String passwordHash, String salt) {
    return {
      'id': id,
      'email': email,
      'password_hash': passwordHash,
      'salt': salt,
      'name': name,
      'role': role,
      'phone': phone,
      'address': address,
      'ngo_status': ngoStatus,
      'registration_number': registrationNumber,
      'cert_photo_path': certPhotoPath,
      'cnic_photo_path': cnicPhotoPath,
      'created_at': createdAt,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? address,
    String? ngoStatus,
    String? registrationNumber,
    String? certPhotoPath,
    String? cnicPhotoPath,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? this.name,
      role: role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      ngoStatus: ngoStatus ?? this.ngoStatus,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      certPhotoPath: certPhotoPath ?? this.certPhotoPath,
      cnicPhotoPath: cnicPhotoPath ?? this.cnicPhotoPath,
      createdAt: createdAt,
    );
  }
}
