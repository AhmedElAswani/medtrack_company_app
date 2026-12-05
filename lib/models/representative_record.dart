class RepresentativeRecord {
  const RepresentativeRecord({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.city,
    required this.isActive,
    required this.visits,
    required this.successRate,
    required this.rating,
    this.archived = false,
    this.invitationPending = false,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String city;
  final bool isActive;
  final int? visits;
  final int? successRate;
  final double? rating;
  final bool archived;
  final bool invitationPending;

  RepresentativeRecord copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? city,
    bool? isActive,
    int? visits,
    int? successRate,
    double? rating,
    bool? archived,
    bool? invitationPending,
  }) {
    return RepresentativeRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      isActive: isActive ?? this.isActive,
      visits: visits ?? this.visits,
      successRate: successRate ?? this.successRate,
      rating: rating ?? this.rating,
      archived: archived ?? this.archived,
      invitationPending: invitationPending ?? this.invitationPending,
    );
  }
}
