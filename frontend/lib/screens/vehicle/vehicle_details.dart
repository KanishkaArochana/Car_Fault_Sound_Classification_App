import 'dart:io';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../car_faults_detection_screen/recording_screen.dart';
import '../car_faults_detection_screen/history_screen.dart';
import '../maintenance/maintenance_screen.dart';
import 'vehicle_service.dart';
import 'update_vehicle.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> vehicleData;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicleData,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  late String _vehicleId;

  @override
  void initState() {
    super.initState();
    _vehicleId = widget.vehicleData['id']?.toString() ?? '';
  }

  Widget _buildImageBanner(String imageUrl) {
    if (imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
        return Image.network(
          imageUrl,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackBanner(),
        );
      }
      try {
        final file = File(imageUrl);
        if (file.existsSync()) {
          return Image.file(
            file,
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
          );
        }
      } catch (e) {
        debugPrint('Error loading vehicle image: $e');
      }
    }
    return _buildFallbackBanner();
  }

  Widget _buildFallbackBanner() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.directions_car_rounded, size: 72, color: Colors.white),
            SizedBox(height: 8),
            Text(
              'My Vehicle Profile',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionShortcut({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8.0),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteVehicle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: const Text('Are you sure you want to remove this vehicle from your garage?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.faultRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      VehicleService().deleteVehicle(_vehicleId);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicle removed successfully!'),
          backgroundColor: AppColors.faultRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: VehicleService(),
      builder: (context, _) {
        final currentVehicle = VehicleService().getVehicleById(_vehicleId) ?? widget.vehicleData;

        final make = currentVehicle['make'] ?? '';
        final model = currentVehicle['model'] ?? '';
        final year = currentVehicle['year'] ?? 2020;
        final plateNumber = currentVehicle['plate_number'] ?? '';
        final imageUrl = currentVehicle['image_url'] ?? '';
        final engine = currentVehicle['engine'] ?? '4-Cylinder DOHC';
        final fuelType = currentVehicle['fuel_type'] ?? 'Petrol';
        final transmission = currentVehicle['transmission'] ?? 'Automatic';
        final mileage = currentVehicle['mileage'] ?? '45,000 km';

        return Scaffold(
          backgroundColor: Colors.white,
          body: CustomScrollView(
            slivers: [
              // Sliver App Bar with Vehicle Image
              SliverAppBar(
                expandedHeight: 220.0,
                pinned: true,
                backgroundColor: AppColors.primaryBlue,
                leading: Container(
                  margin: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildImageBanner(imageUrl),
                ),
              ),

              // Content Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vehicle Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$make $model',
                                  style: const TextStyle(
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6.0),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: const Color(0xFFBFDBFE)),
                                      ),
                                      child: Text(
                                        plateNumber,
                                        style: const TextStyle(
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'Year $year',
                                      style: const TextStyle(
                                        fontSize: 14.0,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Edit Button
                          IconButton.filledTonal(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UpdateVehicleDialog(vehicleData: currentVehicle),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_rounded, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24.0),

                      // Quick Action Shortcuts
                      const Text(
                        'Vehicle Shortcuts',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionShortcut(
                              icon: Icons.mic_rounded,
                              title: 'Sound Check',
                              color: AppColors.primaryBlue,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const RecordingScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: _buildActionShortcut(
                              icon: Icons.history_rounded,
                              title: 'Fault History',
                              color: const Color(0xFF8B5CF6),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const HistoryScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: _buildActionShortcut(
                              icon: Icons.build_circle_rounded,
                              title: 'Maintenance',
                              color: AppColors.warningOrange,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const MaintenanceScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28.0),

                      // Technical Specifications
                      const Text(
                        'Vehicle Specifications',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Column(
                        children: [
                          _buildSpecTile(Icons.speed_rounded, 'Odometer / Mileage', mileage),
                          const SizedBox(height: 10.0),
                          _buildSpecTile(Icons.settings_rounded, 'Engine', engine),
                          const SizedBox(height: 10.0),
                          _buildSpecTile(Icons.local_gas_station_rounded, 'Fuel Type', fuelType),
                          const SizedBox(height: 10.0),
                          _buildSpecTile(Icons.swap_vert_circle_rounded, 'Transmission', transmission),
                        ],
                      ),
                      const SizedBox(height: 32.0),

                      // Remove Vehicle Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _deleteVehicle,
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.faultRed),
                          label: const Text('Delete Vehicle from Garage', style: TextStyle(color: AppColors.faultRed, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.faultRed, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
