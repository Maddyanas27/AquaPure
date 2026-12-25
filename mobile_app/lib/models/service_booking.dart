import 'package:cloud_firestore/cloud_firestore.dart';

const serviceTypes = ['Installation', 'Repair / Complaint', 'Filter change / AMC'];
const timeSlots = ['9 AM – 12 PM', '12 PM – 3 PM', '3 PM – 6 PM'];

class ServiceBooking {
  final String id;
  final String userId;
  final String type;
  final String productName;
  final String description;
  final DateTime? preferredDate;
  final String timeSlot;
  final String address;
  final double? lat;
  final double? lng;
  final String status; // open | assigned | in_progress | resolved | cancelled
  final String? technician;
  final DateTime? createdAt;

  const ServiceBooking({
    required this.id,
    required this.userId,
    required this.type,
    required this.productName,
    required this.description,
    required this.preferredDate,
    required this.timeSlot,
    required this.address,
    required this.lat,
    required this.lng,
    required this.status,
    required this.technician,
    required this.createdAt,
  });

  factory ServiceBooking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ServiceBooking(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      type: d['type'] as String? ?? '',
      productName: d['productName'] as String? ?? '',
      description: d['description'] as String? ?? '',
      preferredDate: (d['preferredDate'] as Timestamp?)?.toDate(),
      timeSlot: d['timeSlot'] as String? ?? '',
      address: d['address'] as String? ?? '',
      lat: (d['lat'] as num?)?.toDouble(),
      lng: (d['lng'] as num?)?.toDouble(),
      status: d['status'] as String? ?? 'open',
      technician: d['technician'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
