import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'maintenance_record_model.dart';
import 'maintenance_service.dart';

class RecordDetailsScreen extends StatefulWidget {
  final MaintenanceRecord record;

  const RecordDetailsScreen({super.key, required this.record});

  @override
  State<RecordDetailsScreen> createState() => _RecordDetailsScreenState();
}

class _RecordDetailsScreenState extends State<RecordDetailsScreen> {
  late String _currentStatus;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.record.status;
    _notesController = TextEditingController(text: widget.record.description);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();

    final hour = dt.hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayHourStr = displayHour.toString().padLeft(2, '0');
    final displayMinuteStr = dt.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $displayHourStr:$displayMinuteStr $period';
  }

  void _showStatusSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  'Change Status',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Divider(height: 1),
              _buildStatusOption('Pending', 'Active'),
              _buildStatusOption('In Progress', 'In Progress'),
              _buildStatusOption('Fixed', 'Resolved'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(String displayName, String dbValue) {
    final bool isSelected = _currentStatus == dbValue;
    return ListTile(
      title: Text(
        displayName,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check_rounded, color: AppColors.primaryBlue) : null,
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _currentStatus = dbValue;
        });
      },
    );
  }

  void _saveChanges() {
    final newNotes = _notesController.text.trim();
    MaintenanceService().updateRecord(
      widget.record.id,
      notes: newNotes,
      status: _currentStatus,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Changes saved successfully!"),
        backgroundColor: AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _deleteRecord() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Are you sure you want to remove this maintenance record?'),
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
      MaintenanceService().deleteRecord(widget.record.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Maintenance record deleted!"),
          backgroundColor: AppColors.faultRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildDetailRow(String label, Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: valueWidget,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTextValue(String value) {
    return Text(
      value,
      textAlign: TextAlign.end,
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildStatusPill() {
    Color statusColor;
    Color statusBg;
    String displayStatus;

    if (_currentStatus == 'Resolved') {
      statusColor = AppColors.successGreen;
      statusBg = const Color(0xFFDCFCE7);
      displayStatus = 'Fixed';
    } else if (_currentStatus == 'In Progress') {
      statusColor = AppColors.warningOrange;
      statusBg = const Color(0xFFFEF3C7);
      displayStatus = 'In Progress';
    } else {
      statusColor = AppColors.primaryBlue;
      statusBg = const Color(0xFFEFF6FF);
      displayStatus = 'Pending';
    }

    return GestureDetector(
      onTap: _showStatusSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: statusBg,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayStatus,
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 4.0),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: statusColor,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.record.faultCode.isNotEmpty && widget.record.faultCode != 'N/A'
        ? '${widget.record.faultCode} - ${widget.record.faultName}'
        : widget.record.faultName;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Record Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8.0),
                      Text(
                        titleText,
                        style: const TextStyle(
                          fontSize: 22.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      _buildDetailRow('Date', _buildDetailTextValue(_formatDateTime(widget.record.serviceDate))),
                      _buildDetailRow('Vehicle', _buildDetailTextValue(widget.record.vehicleName)),
                      _buildDetailRow(
                        'Solution',
                        _buildDetailTextValue(
                          widget.record.solutions.isNotEmpty && widget.record.solutions.first.trim().isNotEmpty
                              ? widget.record.solutions.join(', ')
                              : 'Standard routine inspection.',
                        ),
                      ),
                      _buildDetailRow('Status', _buildStatusPill()),
                      const SizedBox(height: 24.0),
                      const Text(
                        'Notes',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      TextFormField(
                        controller: _notesController,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        decoration: InputDecoration(
                          hintText: 'Write diagnostic or maintenance comments...',
                          fillColor: const Color(0xFFF8FAFC),
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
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
                        ),
                        style: const TextStyle(
                          fontSize: 15.0,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20.0),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _deleteRecord,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.faultRed, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          foregroundColor: AppColors.faultRed,
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
