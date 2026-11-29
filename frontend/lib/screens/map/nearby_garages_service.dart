import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class Garage {
  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final bool openNow;
  final String openingHours;
  final String phone;
  final List<String> services;
  final double latitude;
  final double longitude;

  Garage({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.openNow,
    required this.openingHours,
    required this.phone,
    required this.services,
    required this.latitude,
    required this.longitude,
  });
}

class NearbyGaragesService {
  static final NearbyGaragesService _instance = NearbyGaragesService._internal();
  factory NearbyGaragesService() => _instance;
  NearbyGaragesService._internal();

  final List<Garage> _garages = [
    Garage(
      id: 'g1',
      name: 'Apex Mechanical & Sound Diagnostics',
      address: '142 Baseline Road, Colombo 09',
      distanceKm: 1.2,
      rating: 4.8,
      reviewsCount: 142,
      openNow: true,
      openingHours: '8:00 AM - 6:30 PM',
      phone: '0112684920',
      services: ['Sound Diagnostics', 'OBD Scanning', 'Engine Overhaul', 'Oil Service'],
      latitude: 6.9271,
      longitude: 79.8732,
    ),
    Garage(
      id: 'g2',
      name: 'Metro Motors & Wheel Alignment',
      address: '87 Galle Road, Colombo 03 (Kollupitiya)',
      distanceKm: 2.5,
      rating: 4.6,
      reviewsCount: 98,
      openNow: true,
      openingHours: '8:30 AM - 7:00 PM',
      phone: '0112573412',
      services: ['Wheel Alignment', 'Suspension Repair', 'Brake Systems', 'Tire Care'],
      latitude: 6.9062,
      longitude: 79.8519,
    ),
    Garage(
      id: 'g3',
      name: 'Elite Auto Care & Hybrid Center',
      address: '34 High Level Road, Nugegoda',
      distanceKm: 4.1,
      rating: 4.9,
      reviewsCount: 210,
      openNow: true,
      openingHours: '8:00 AM - 8:00 PM',
      phone: '0112821945',
      services: ['Hybrid Battery Service', 'Electrical Wiring', 'Engine Tuning', 'Full Service'],
      latitude: 6.8722,
      longitude: 79.8988,
    ),
    Garage(
      id: 'g4',
      name: 'Thimira Auto Engineering Works',
      address: '256 Kandy Road, Kiribathgoda',
      distanceKm: 5.8,
      rating: 4.5,
      reviewsCount: 76,
      openNow: false,
      openingHours: '8:30 AM - 5:30 PM (Opens 8:30 AM)',
      phone: '0112910384',
      services: ['Gearbox Repair', 'Clutch Replacement', 'Radiator Flush', 'Brake Pads'],
      latitude: 6.9803,
      longitude: 79.9298,
    ),
    Garage(
      id: 'g5',
      name: 'Central Roadside & Breakdown Recovery',
      address: '512 Kotte Road, Rajagiriya',
      distanceKm: 3.0,
      rating: 4.7,
      reviewsCount: 165,
      openNow: true,
      openingHours: '24 Hours Emergency Service',
      phone: '0771234890',
      services: ['24/7 Breakdown Assistance', 'Towing Service', 'Jump Start', 'Quick Fix'],
      latitude: 6.9101,
      longitude: 79.8967,
    ),
    Garage(
      id: 'g6',
      name: 'Silverline Precision Tune & Exhaust',
      address: '19 Havelock Road, Colombo 05',
      distanceKm: 3.7,
      rating: 4.4,
      reviewsCount: 54,
      openNow: false,
      openingHours: '9:00 AM - 6:00 PM',
      phone: '0112589021',
      services: ['Exhaust Repair', 'Muffler Diagnostics', 'Catalytic Converter', 'Emission Test'],
      latitude: 6.8914,
      longitude: 79.8643,
    ),
  ];

  List<Garage> getGarages({String query = '', String filter = 'all'}) {
    List<Garage> list = List.of(_garages);

    // Apply Filter
    if (filter == 'open_now') {
      list = list.where((g) => g.openNow).toList();
    } else if (filter == 'top_rated') {
      list = list.where((g) => g.rating >= 4.7).toList();
    }

    // Apply Search Query
    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      list = list.where((g) {
        final matchesName = g.name.toLowerCase().contains(q);
        final matchesAddress = g.address.toLowerCase().contains(q);
        final matchesService = g.services.any((s) => s.toLowerCase().contains(q));
        return matchesName || matchesAddress || matchesService;
      }).toList();
    }

    // Sort by distance ascending
    list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching call: $e');
    }
  }

  Future<void> openDirections(Garage garage) async {
    // Universal Google Maps directions URL
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${garage.latitude},${garage.longitude}&destination_place_id=${Uri.encodeComponent(garage.name)}'
    );
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch maps URL: $url');
      }
    } catch (e) {
      debugPrint('Error launching maps: $e');
    }
  }
}
