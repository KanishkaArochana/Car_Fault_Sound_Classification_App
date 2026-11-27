import 'package:flutter/foundation.dart';
import 'maintenance_record_model.dart';

class MaintenanceService extends ChangeNotifier {
  static final MaintenanceService _instance = MaintenanceService._internal();
  factory MaintenanceService() => _instance;
  MaintenanceService._internal();

  final List<Map<String, dynamic>> _vehicles = [
    {'id': 'all', 'name': 'All Vehicles', 'plate': ''},
    {'id': 'v1', 'name': 'Toyota Corolla 2020', 'plate': 'CAB-4521'},
    {'id': 'v2', 'name': 'Honda Civic 2019', 'plate': 'WP-KX-8910'},
  ];

  final List<MaintenanceRecord> _records = [
    MaintenanceRecord(
      id: 'rec_001',
      userId: 'user_1',
      vehicleId: 'v1',
      vehicleName: 'Toyota Corolla 2020',
      source: 'Routine Service',
      faultCode: 'SERVICE',
      faultName: 'Routine Maintenance / Oil Service',
      description: 'Engine oil (5W-30 Synthetic) and OEM oil filter replaced. Checked fluid levels and air filter condition.',
      solutions: ['Change engine oil & filter every 5,000 km.', 'Inspect coolant level.'],
      confidence: 1.0,
      serviceDate: DateTime.now().subtract(const Duration(days: 28)),
      status: 'Resolved',
    ),
    MaintenanceRecord(
      id: 'rec_002',
      userId: 'user_1',
      vehicleId: 'v1',
      vehicleName: 'Toyota Corolla 2020',
      source: 'OBD Code Lookup',
      faultCode: 'P0301',
      faultName: 'Cylinder 1 Misfire',
      description: 'Engine was stuttering slightly during cold starts. Diagnostic scanner triggered cylinder 1 misfire code.',
      solutions: ['Inspect and replace spark plug on cylinder 1.', 'Check ignition coil resistance.'],
      confidence: 0.94,
      serviceDate: DateTime.now().subtract(const Duration(days: 12)),
      status: 'Active',
    ),
    MaintenanceRecord(
      id: 'rec_003',
      userId: 'user_1',
      vehicleId: 'v2',
      vehicleName: 'Honda Civic 2019',
      source: 'Brake Inspection',
      faultCode: 'BRAKE',
      faultName: 'Front Brake Pads & Rotor Inspection',
      description: 'High-pitch squeaking sound when braking from high speeds. Front pads measured at 3mm thickness remaining.',
      solutions: ['Install new ceramic brake pads.', 'Resurface front brake rotors.'],
      confidence: 1.0,
      serviceDate: DateTime.now().subtract(const Duration(days: 4)),
      status: 'In Progress',
    ),
  ];

  List<Map<String, dynamic>> get vehicles => List.unmodifiable(_vehicles);

  List<MaintenanceRecord> getRecords({String vehicleId = 'all'}) {
    if (vehicleId == 'all') {
      return List.unmodifiable(_records);
    }
    return _records.where((r) => r.vehicleId == vehicleId).toList();
  }

  void addRecord(MaintenanceRecord record) {
    _records.insert(0, record);
    notifyListeners();
  }

  void updateRecord(String id, {String? notes, String? status}) {
    final index = _records.indexWhere((r) => r.id == id);
    if (index != -1) {
      if (notes != null) {
        _records[index].description = notes;
      }
      if (status != null) {
        _records[index].status = status;
      }
      notifyListeners();
    }
  }

  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
