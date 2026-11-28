import 'dart:io';
import 'package:flutter/foundation.dart';

class VehicleService extends ChangeNotifier {
  static final VehicleService _instance = VehicleService._internal();
  factory VehicleService() => _instance;
  VehicleService._internal();

  final List<Map<String, dynamic>> _vehicles = [
    {
      'id': 'v1',
      'make': 'Toyota',
      'model': 'Corolla',
      'year': 2020,
      'plate_number': 'CAB-4521',
      'image_url': '',
      'engine': '1.8L Dual VVT-i 4-Cylinder',
      'fuel_type': 'Petrol',
      'transmission': 'CVT Automatic',
      'mileage': '48,500 km',
    },
    {
      'id': 'v2',
      'make': 'Honda',
      'model': 'Civic',
      'year': 2019,
      'plate_number': 'WP-KX-8910',
      'image_url': '',
      'engine': '1.5L VTEC Turbo',
      'fuel_type': 'Petrol',
      'transmission': 'CVT Automatic',
      'mileage': '62,100 km',
    },
  ];

  List<Map<String, dynamic>> get vehicles => List.unmodifiable(_vehicles);

  Map<String, dynamic>? getVehicleById(String id) {
    final index = _vehicles.indexWhere((v) => v['id'] == id);
    if (index != -1) return _vehicles[index];
    return null;
  }

  void addVehicle({
    required String make,
    required String model,
    required int year,
    required String plateNumber,
    String imageUrl = '',
    String engine = '4-Cylinder DOHC',
    String fuelType = 'Petrol',
    String transmission = 'Automatic',
    String mileage = '10,000 km',
  }) {
    final newVehicle = {
      'id': 'v_${DateTime.now().millisecondsSinceEpoch}',
      'make': make,
      'model': model,
      'year': year,
      'plate_number': plateNumber,
      'image_url': imageUrl,
      'engine': engine,
      'fuel_type': fuelType,
      'transmission': transmission,
      'mileage': mileage,
    };
    _vehicles.add(newVehicle);
    notifyListeners();
  }

  void updateVehicle(String id, Map<String, dynamic> updatedData) {
    final index = _vehicles.indexWhere((v) => v['id'] == id);
    if (index != -1) {
      _vehicles[index] = {
        ..._vehicles[index],
        ...updatedData,
      };
      notifyListeners();
    }
  }

  void deleteVehicle(String id) {
    _vehicles.removeWhere((v) => v['id'] == id);
    notifyListeners();
  }
}
