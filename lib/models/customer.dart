/// Customer model - represents a school/customer
class Customer {
  final String name;
  final String? schoolName;
  final String? logoPath;
  final String? address;
  final String? contact;
  final String? email;

  Customer({
    required this.name,
    this.schoolName,
    this.logoPath,
    this.address,
    this.contact,
    this.email,
  });

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      name: map['name'] as String,
      schoolName: map['school_name'] as String?,
      logoPath: map['logo'] as String?,
      address: map['address'] as String?,
      contact: map['contact'] as String?,
      email: map['email'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'school_name': schoolName,
      'logo': logoPath,
      'address': address,
      'contact': contact,
      'email': email,
    };
  }

  @override
  String toString() => 'Customer(name: $name, school: $schoolName)';
}
