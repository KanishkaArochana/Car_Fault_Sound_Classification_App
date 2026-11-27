class MaintenanceRecord {
  final String id;
  final String userId;
  final String vehicleId;
  final String vehicleName;
  final String source;
  final String faultCode;
  final String faultName;
  String description;
  final List<String> solutions;
  final double confidence;
  final DateTime serviceDate;
  String status; // 'Active', 'In Progress', 'Resolved'

  MaintenanceRecord({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.vehicleName,
    required this.source,
    required this.faultCode,
    required this.faultName,
    required this.description,
    required this.solutions,
    required this.confidence,
    required this.serviceDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'vehicle_id': vehicleId,
      'vehicle_name': vehicleName,
      'source': source,
      'fault_code': faultCode,
      'fault_name': faultName,
      'description': description,
      'solutions': solutions,
      'confidence': confidence,
      'service_date': serviceDate.toIso8601String(),
      'status': status,
    };
  }

  factory MaintenanceRecord.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parsedDate;
    if (map['service_date'] is String) {
      parsedDate = DateTime.tryParse(map['service_date']) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return MaintenanceRecord(
      id: docId,
      userId: map['user_id'] ?? '',
      vehicleId: map['vehicle_id'] ?? '',
      vehicleName: map['vehicle_name'] ?? 'Unknown Vehicle',
      source: map['source'] ?? 'Manual Entry',
      faultCode: map['fault_code'] ?? '',
      faultName: map['fault_name'] ?? '',
      description: map['description'] ?? '',
      solutions: List<String>.from(map['solutions'] ?? []),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 1.0,
      serviceDate: parsedDate,
      status: map['status'] ?? 'Active',
    );
  }
}
