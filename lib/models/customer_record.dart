class CustomerRecord {
  const CustomerRecord({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.isActive,
    this.archived = false,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String email;
  final bool isActive;
  final bool archived;
  final double? latitude;
  final double? longitude;

  CustomerRecord copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? phone,
    String? email,
    bool? isActive,
    bool? archived,
    double? latitude,
    double? longitude,
  }) {
    return CustomerRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isActive: isActive ?? this.isActive,
      archived: archived ?? this.archived,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
