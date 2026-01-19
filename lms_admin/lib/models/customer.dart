/// Customer model for admin database
class Customer {
  final int? id;
  final String name;
  final String? schoolName;
  final String? logoPath;
  final String? address;
  final String? contact;
  final String? email;
  final int licenseMonths;
  final int maxBoards;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Customer({
    this.id,
    required this.name,
    this.schoolName,
    this.logoPath,
    this.address,
    this.contact,
    this.email,
    this.licenseMonths = 12,
    this.maxBoards = 5,
    this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      name: map['name'] as String,
      schoolName: map['school_name'] as String?,
      logoPath: map['logo_path'] as String?,
      address: map['address'] as String?,
      contact: map['contact'] as String?,
      email: map['email'] as String?,
      licenseMonths: map['license_months'] as int? ?? 12,
      maxBoards: map['max_boards'] as int? ?? 5,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'school_name': schoolName,
      'logo_path': logoPath,
      'address': address,
      'contact': contact,
      'email': email,
      'license_months': licenseMonths,
      'max_boards': maxBoards,
      'created_at':
          createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  /// Create JSON for license file (used when writing to USB)
  Map<String, dynamic> toLicenseCustomerMap() {
    return {
      'name': name,
      'school_name': schoolName,
      'logo_path': logoPath,
      'address': address,
      'contact': contact,
      'email': email,
    };
  }

  Customer copyWith({
    int? id,
    String? name,
    String? schoolName,
    String? logoPath,
    String? address,
    String? contact,
    String? email,
    int? licenseMonths,
    int? maxBoards,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      schoolName: schoolName ?? this.schoolName,
      logoPath: logoPath ?? this.logoPath,
      address: address ?? this.address,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      licenseMonths: licenseMonths ?? this.licenseMonths,
      maxBoards: maxBoards ?? this.maxBoards,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
