import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'maintenance_record_model.dart';
import 'maintenance_service.dart';

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedVehicleId;
  String? _selectedVehicleName;
  DateTime _selectedDate = DateTime.now();
  String _selectedCodeKey = 'SERVICE';
  String _customCode = '';
  String _customTitle = '';
  final _solutionController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedStatus = 'Pending'; // 'Pending', 'In Progress', 'Fixed'

  final List<Map<String, String>> _predefinedCodes = [
    {'code': 'SERVICE', 'title': 'Routine Maintenance / Oil Service'},
    {'code': 'BRAKE', 'title': 'Brake Pads & Rotor Inspection'},
    {'code': 'BATTERY', 'title': 'Battery Health Check & Replacement'},
    {'code': 'TIRE', 'title': 'Tire Rotation & Wheel Alignment'},
    {'code': 'P0301', 'title': 'Cylinder 1 Misfire'},
    {'code': 'P0302', 'title': 'Cylinder 2 Misfire'},
    {'code': 'P0300', 'title': 'Random/Multiple Cylinder Misfire'},
    {'code': 'P0101', 'title': 'Mass Air Flow Sensor Performance'},
    {'code': 'P0420', 'title': 'Catalyst System Efficiency Below Threshold'},
    {'code': 'P0171', 'title': 'System Too Lean (Bank 1)'},
    {'code': 'CUSTOM', 'title': 'Enter Custom Code / Service...'},
  ];

  @override
  void initState() {
    super.initState();
    final vehicles = MaintenanceService().vehicles.where((v) => v['id'] != 'all').toList();
    if (vehicles.isNotEmpty) {
      _selectedVehicleId = vehicles.first['id'];
      _selectedVehicleName = vehicles.first['name'];
    }
  }

  @override
  void dispose() {
    _solutionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatDateDisplay(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();
    return '$day/$month/$year';
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedVehicleId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a vehicle first.')),
        );
        return;
      }

      String dbStatus = 'Active';
      if (_selectedStatus == 'Fixed') {
        dbStatus = 'Resolved';
      } else if (_selectedStatus == 'In Progress') {
        dbStatus = 'In Progress';
      }

      String code = '';
      String title = '';

      if (_selectedCodeKey == 'CUSTOM') {
        code = _customCode.trim().toUpperCase();
        title = _customTitle.trim();
      } else {
        final match = _predefinedCodes.firstWhere((c) => c['code'] == _selectedCodeKey);
        code = match['code']!;
        title = match['title']!;
      }

      if (code.isEmpty) code = 'SERVICE';
      if (title.isEmpty) title = 'Custom Diagnostic Entry';

      final newRecord = MaintenanceRecord(
        id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'current_user',
        vehicleId: _selectedVehicleId!,
        vehicleName: _selectedVehicleName ?? 'My Vehicle',
        source: 'Manual Entry',
        faultCode: code,
        faultName: title,
        description: _notesController.text.trim(),
        solutions: _solutionController.text.trim().isNotEmpty
            ? [_solutionController.text.trim()]
            : ['Scheduled routine inspection completed.'],
        confidence: 1.0,
        serviceDate: _selectedDate,
        status: dbStatus,
      );

      MaintenanceService().addRecord(newRecord);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maintenance record added successfully!'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = MaintenanceService().vehicles.where((v) => v['id'] != 'all').toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Maintenance Record',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18.0),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Vehicle',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedVehicleId,
                      decoration: const InputDecoration(border: InputBorder.none),
                      items: vehicles.map((v) {
                        final plate = v['plate'] ?? '';
                        return DropdownMenuItem<String>(
                          value: v['id'].toString(),
                          child: Text(plate.isNotEmpty ? '${v['name']}  •  $plate' : v['name']),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final match = vehicles.firstWhere((v) => v['id'] == val);
                          setState(() {
                            _selectedVehicleId = val;
                            _selectedVehicleName = match['name'];
                          });
                        }
                      },
                      validator: (val) => val == null ? 'Select a vehicle' : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                const Text(
                  'Date',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDateDisplay(_selectedDate),
                          style: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        const Icon(Icons.calendar_today_rounded, size: 20, color: AppColors.primaryBlue),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                const Text(
                  'Service / Fault Category',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCodeKey,
                      decoration: const InputDecoration(border: InputBorder.none),
                      items: _predefinedCodes.map((c) {
                        return DropdownMenuItem<String>(
                          value: c['code'],
                          child: Text(
                            c['code'] == 'CUSTOM'
                                ? c['title']!
                                : '${c['code']} - ${c['title']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCodeKey = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                if (_selectedCodeKey == 'CUSTOM') ...[
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Custom Code (Optional)',
                      hintText: 'e.g. BRAKE, OIL, P0440',
                      fillColor: const Color(0xFFF8FAFC),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                    ),
                    onChanged: (val) => _customCode = val,
                  ),
                  const SizedBox(height: 16.0),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Service Title *',
                      hintText: 'e.g. Radiator Flush & Hose Replacement',
                      fillColor: const Color(0xFFF8FAFC),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Enter title' : null,
                    onChanged: (val) => _customTitle = val,
                  ),
                  const SizedBox(height: 20.0),
                ],

                const Text(
                  'Solutions / Repairs Done',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _solutionController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Replaced oil filter, topped up brake fluid',
                    fillColor: const Color(0xFFF8FAFC),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                ),
                const SizedBox(height: 20.0),

                const Text(
                  'Notes / Additional Remarks',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write any additional observations or garage remarks...',
                    fillColor: const Color(0xFFF8FAFC),
                    filled: true,
                    contentPadding: const EdgeInsets.all(16.0),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                ),
                const SizedBox(height: 20.0),

                const Text(
                  'Status',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: ['Pending', 'In Progress', 'Fixed'].map((status) {
                    final isSelected = _selectedStatus == status;
                    Color color = AppColors.primaryBlue;
                    if (status == 'Fixed') color = AppColors.successGreen;
                    if (status == 'In Progress') color = AppColors.warningOrange;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedStatus = status;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          decoration: BoxDecoration(
                            color: isSelected ? color.withOpacity(0.12) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: isSelected ? color : const Color(0xFFE2E8F0),
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            status,
                            style: TextStyle(
                              color: isSelected ? color : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32.0),

                PrimaryButton(
                  text: 'Save Maintenance Record',
                  onPressed: _saveForm,
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
