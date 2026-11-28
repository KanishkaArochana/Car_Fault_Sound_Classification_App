import 'dart:io';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class MyVehicleCard extends StatelessWidget {
  final String make;
  final String model;
  final int year;
  final String plateNumber;
  final String imageUrl;
  final VoidCallback? onTap;

  const MyVehicleCard({
    super.key,
    required this.make,
    required this.model,
    required this.year,
    required this.plateNumber,
    required this.imageUrl,
    this.onTap,
  });

  Widget _buildFallbackIcon() {
    return Container(
      color: const Color(0xFFEFF6FF),
      alignment: Alignment.center,
      child: const Icon(
        Icons.directions_car_filled_rounded,
        size: 38,
        color: AppColors.primaryBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = _buildFallbackIcon();

    if (imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
        imageWidget = Image.network(
          imageUrl,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
        );
      } else {
        try {
          final file = File(imageUrl);
          if (file.existsSync()) {
            imageWidget = Image.file(
              file,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            );
          }
        } catch (e) {
          debugPrint("Error loading vehicle image: $e");
        }
      }
    }

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: const BorderSide(
          color: Color(0xFFE2E8F0),
          width: 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              // Vehicle Image Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: imageWidget,
                ),
              ),
              const SizedBox(width: 16.0),
              // Vehicle Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$make $model',
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6.0),
                          ),
                          child: Text(
                            plateNumber,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          '$year',
                          style: const TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
