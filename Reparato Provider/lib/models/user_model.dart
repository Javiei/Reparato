import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { customer, provider, both }

class AppUser {
  final String uid;
  final String email;
  final String? phone;
  final String displayName;
  final String? photoUrl;
  final UserRole role;
  final String activeRole; // 'customer' or 'provider'
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? address;
  final ProviderProfile? providerProfile;

  AppUser({
    required this.uid,
    required this.email,
    this.phone,
    required this.displayName,
    this.photoUrl,
    required this.role,
    required this.activeRole,
    required this.createdAt,
    this.updatedAt,
    this.address,
    this.providerProfile,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      phone: data['phone'],
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.customer,
      ),
      activeRole: data['activeRole'] ?? 'customer',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      address: data['address'],
      providerProfile: data['providerProfile'] != null
          ? ProviderProfile.fromMap(data['providerProfile'])
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'phone': phone,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role.toString().split('.').last,
      'activeRole': activeRole,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'address': address,
      'providerProfile': providerProfile?.toMap(),
    };
  }

  AppUser copyWith({
    String? email,
    String? phone,
    String? displayName,
    String? photoUrl,
    UserRole? role,
    String? activeRole,
    DateTime? updatedAt,
    String? address,
    ProviderProfile? providerProfile,
  }) {
    return AppUser(
      uid: uid,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      activeRole: activeRole ?? this.activeRole,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      address: address ?? this.address,
      providerProfile: providerProfile ?? this.providerProfile,
    );
  }
}

class ProviderProfile {
  final List<String> services;
  final Map<String, double> servicePrices; // Maps service type string to price
  final double rating;
  final int completedJobs;
  final bool isAvailable;
  final GeoPoint? location;
  final String? address;
  final String? bio;

  ProviderProfile({
    required this.services,
    this.servicePrices = const {},
    this.rating = 0.0,
    this.completedJobs = 0,
    this.isAvailable = true,
    this.location,
    this.address,
    this.bio,
  });

  factory ProviderProfile.fromMap(Map<String, dynamic> map) {
    // Convert dynamic map to Map<String, double>
    final rawPrices = map['servicePrices'] as Map<String, dynamic>? ?? {};
    final prices = rawPrices.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );

    return ProviderProfile(
      services: List<String>.from(map['services'] ?? []),
      servicePrices: prices,
      rating: (map['rating'] ?? 0.0).toDouble(),
      completedJobs: map['completedJobs'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      location: map['location'] as GeoPoint?,
      address: map['address'],
      bio: map['bio'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'services': services,
      'servicePrices': servicePrices,
      'rating': rating,
      'completedJobs': completedJobs,
      'isAvailable': isAvailable,
      'location': location,
      'address': address,
      'bio': bio,
    };
  }

  ProviderProfile copyWith({
    List<String>? services,
    Map<String, double>? servicePrices,
    double? rating,
    int? completedJobs,
    bool? isAvailable,
    GeoPoint? location,
    String? address,
    String? bio,
  }) {
    return ProviderProfile(
      services: services ?? this.services,
      servicePrices: servicePrices ?? this.servicePrices,
      rating: rating ?? this.rating,
      completedJobs: completedJobs ?? this.completedJobs,
      isAvailable: isAvailable ?? this.isAvailable,
      location: location ?? this.location,
      address: address ?? this.address,
      bio: bio ?? this.bio,
    );
  }
}
