import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'vehicle_service.dart';

class UpdateVehicleDialog extends StatefulWidget {
  final Map<String, dynamic> vehicleData;

  const UpdateVehicleDialog({
    super.key,
    required this.vehicleData,
  });

  @override
  State<UpdateVehicleDialog> createState() => _UpdateVehicleDialogState();
}

class _UpdateVehicleDialogState extends State<UpdateVehicleDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _makeController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _plateController;
  late TextEditingController _mileageController;
  final _picker = ImagePicker();

  File? _newSelectedImage;
  String _currentImageUrl = '';
  late String _vehicleId;

  @override
  void initState() {
    super.initState();
    _vehicleId = widget.vehicleData['id']?.toString() ?? '';
    _currentImageUrl = widget.vehicleData['image_url'] ?? '';

    _makeController = TextEditingController(text: widget.vehicleData['make'] ?? '');
    _modelController = TextEditingController(text: widget.vehicleData['model'] ?? '');
    _yearController = TextEditingController(text: widget.vehicleData['year']?.toString() ?? '');
    _plateController = TextEditingController(text: widget.vehicleData['plate_number'] ?? '');
    _mileageController = TextEditingController(text: widget.vehicleData['mileage'] ?? '');
  }

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _plateController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.primaryBlue),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await _picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    setState(() {
                      _newSelectedImage = File(picked.path);
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primaryBlue),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await _picker.pickImage(source: ImageSource.camera);
                  if (picked != null) {
                    setState(() {
                      _newSelectedImage = File(picked.path);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      final updatedData = {
        'make': _makeController.text.trim(),
        'model': _modelController.text.trim(),
        'year': int.tryParse(_yearController.text.trim()) ?? 2020,
        'plate_number': _plateController.text.trim().toUpperCase(),
        'mileage': _mileageController.text.trim().isNotEmpty
            ? _mileageController.text.trim()
            : widget.vehicleData['mileage'] ?? '',
        if (_newSelectedImage != null) 'image_url': _newSelectedImage!.path,
      };

      VehicleService().updateVehicle(_vehicleId, updatedData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicle details updated successfully!'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, updatedData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Vehicle',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle Photo Picker
                Center(
                  child: InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(16.0),
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.0),
                        child: _newSelectedImage != null
                            ? Image.file(_newSelectedImage!, width: 110, height: 110, fit: BoxFit.cover)
                            : (_currentImageUrl.isNotEmpty
                                ? Image.file(File(_currentImageUrl), width: 110, height: 110, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.camera_alt_rounded, size: 36, color: AppColors.textSecondary))
                                : const Icon(Icons.camera_alt_rounded, size: 36, color: AppColors.textSecondary)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6.0),
                const Center(
                  child: Text(
                    'Tap to change photo',
                    style: TextStyle(fontSize: 12.0, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 24.0),

                // Make
                _buildFieldLabel('Make (Brand)'),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _makeController,
                  decoration: _buildInputDecoration(hintText: 'e.g. Toyota, Honda'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter vehicle make' : null,
                ),
                const SizedBox(height: 18.0),

                // Model
                _buildFieldLabel('Model'),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _modelController,
                  decoration: _buildInputDecoration(hintText: 'e.g. Corolla, Civic'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter vehicle model' : null,
                ),
                const SizedBox(height: 18.0),

                // Year
                _buildFieldLabel('Year of Manufacture'),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  decoration: _buildInputDecoration(hintText: 'e.g. 2020'),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter year';
                    final y = int.tryParse(val.trim());
                    if (y == null || y < 1980 || y > 2030) return 'Enter a valid year';
                    return null;
                  },
                ),
                const SizedBox(height: 18.0),

                // License Plate
                _buildFieldLabel('License Plate Number'),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _plateController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _buildInputDecoration(hintText: 'e.g. CAB-4521'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter plate number' : null,
                ),
                const SizedBox(height: 18.0),

                // Current Mileage
                _buildFieldLabel('Mileage / Odometer'),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _mileageController,
                  decoration: _buildInputDecoration(hintText: 'e.g. 48,500 km'),
                ),
                const SizedBox(height: 32.0),

                PrimaryButton(
                  text: 'Save Changes',
                  onPressed: _saveChanges,
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _buildInputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14.0),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
    );
  }
}
