import 'package:cloud_firestore/cloud_firestore.dart';
import 'service_model.dart';

enum BookingStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
  rejected,
  waitingConfirmation,
}

class Booking {
  final String id;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final String? customerPhoto;
  final String? providerId;
  final String? providerName;
  final String? providerPhone;
  final String? providerPhoto;
  final ServiceType serviceType;
  final String serviceName;
  final HouseSize? houseSize;
  final DateTime scheduledDate;
  final String scheduledTime;
  final GeoPoint location;
  final String address;
  final BookingStatus status;
  final double estimatedPrice;
  final double? finalPrice;
  final String? notes;
  final String? customerDescription;
  final bool chatStarted;
  final String? beforePhotoUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  Booking({
    required this.id,
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    this.customerPhoto,
    this.providerId,
    this.providerName,
    this.providerPhone,
    this.providerPhoto,
    required this.serviceType,
    required this.serviceName,
    this.houseSize,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.location,
    required this.address,
    required this.status,
    required this.estimatedPrice,
    this.finalPrice,
    this.notes,
    this.customerDescription,
    this.chatStarted = false,
    this.beforePhotoUrl,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'],
      customerPhoto: data['customerPhoto'],
      providerId: data['providerId'],
      providerName: data['providerName'],
      providerPhone: data['providerPhone'],
      providerPhoto: data['providerPhoto'],
      serviceType: ServiceType.values.firstWhere(
        (e) => e.toString() == 'ServiceType.${data['serviceType']}',
        orElse: () => ServiceType.plumbing,
      ),
      serviceName: data['serviceName'] ?? '',
      houseSize: data['houseSize'] != null
          ? HouseSize.values.firstWhere(
              (e) => e.toString() == 'HouseSize.${data['houseSize']}',
              orElse: () => HouseSize.medium,
            )
          : null,
      scheduledDate: (data['scheduledDate'] as Timestamp).toDate(),
      scheduledTime: data['scheduledTime'] ?? '',
      location: data['location'] as GeoPoint,
      address: data['address'] ?? '',
      status: BookingStatus.values.firstWhere(
        (e) => e.toString() == 'BookingStatus.${data['status']}',
        orElse: () => BookingStatus.pending,
      ),
      estimatedPrice: (data['estimatedPrice'] ?? 0.0).toDouble(),
      finalPrice: data['finalPrice']?.toDouble(),
      notes: data['notes'],
      customerDescription: data['customerDescription'],
      chatStarted: data['chatStarted'] ?? false,
      beforePhotoUrl: data['beforePhotoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerPhoto': customerPhoto,
      'providerId': providerId,
      'providerName': providerName,
      'providerPhone': providerPhone,
      'providerPhoto': providerPhoto,
      'serviceType': serviceType.toString().split('.').last,
      'serviceName': serviceName,
      'houseSize': houseSize?.toString().split('.').last,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'scheduledTime': scheduledTime,
      'location': location,
      'address': address,
      'status': status.toString().split('.').last,
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'notes': notes,
      'customerDescription': customerDescription,
      'chatStarted': chatStarted,
      'beforePhotoUrl': beforePhotoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  Booking copyWith({
    String? providerId,
    String? providerName,
    String? providerPhone,
    String? providerPhoto,
    BookingStatus? status,
    double? finalPrice,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool? chatStarted,
    String? beforePhotoUrl,
  }) {
    return Booking(
      id: id,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerPhoto: customerPhoto,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      providerPhoto: providerPhoto ?? this.providerPhoto,
      serviceType: serviceType,
      serviceName: serviceName,
      houseSize: houseSize,
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
      location: location,
      address: address,
      status: status ?? this.status,
      estimatedPrice: estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      notes: notes,
      customerDescription: customerDescription,
      chatStarted: chatStarted ?? this.chatStarted,
      beforePhotoUrl: beforePhotoUrl ?? this.beforePhotoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

extension BookingStatusExtension on BookingStatus {
  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pendiente';
      case BookingStatus.accepted:
        return 'Aceptado';
      case BookingStatus.inProgress:
        return 'En Progreso';
      case BookingStatus.completed:
        return 'Completado';
      case BookingStatus.cancelled:
        return 'Cancelado';
      case BookingStatus.rejected:
        return 'Rechazado';
      case BookingStatus.waitingConfirmation:
        return 'Por Confirmar (Cliente)';
    }
  }

  int get color {
    switch (this) {
      case BookingStatus.pending:
        return 0xFFFFC107; // Warning yellow
      case BookingStatus.accepted:
        return 0xFF2196F3; // Info blue
      case BookingStatus.inProgress:
        return 0xFFFF9800; // Orange
      case BookingStatus.completed:
        return 0xFF4CAF50; // Success green
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return 0xFFF44336; // Error red
      case BookingStatus.waitingConfirmation:
        return 0xFF9C27B0; // Purple for waiting
    }
  }
}
