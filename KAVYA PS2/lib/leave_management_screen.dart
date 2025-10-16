import 'package:flutter/material.dart';

class LeaveApplicationScreen extends StatefulWidget {
  const LeaveApplicationScreen({super.key});

  @override
  State<LeaveApplicationScreen> createState() => _LeaveApplicationScreenState();
}

class _LeaveApplicationScreenState extends State<LeaveApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customReasonController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedLeaveType = '';
  String _selectedReason = '';
  bool _isHalfDay = false;

  final List<Map<String, dynamic>> leaveTypes = [
    {'name': 'Sick Leave', 'icon': Icons.local_hospital, 'color': Color(0xFFf72585)},
    {'name': 'Casual Leave', 'icon': Icons.beach_access, 'color': Color(0xFF06d6a0)},
    {'name': 'Annual Leave', 'icon': Icons.event, 'color': Color(0xFF4c6ef5)},
    {'name': 'Emergency Leave', 'icon': Icons.emergency, 'color': Color(0xFFffd60a)},
    {'name': 'Maternity/Paternity', 'icon': Icons.child_care, 'color': Color(0xFF7c3aed)},
    {'name': 'Personal Leave', 'icon': Icons.person, 'color': Color(0xFF4cc9f0)},
  ];

  final List<String> commonReasons = [
    'Personal illness',
    'Family emergency',
    'Medical appointment',
    'Family function/wedding',
    'Personal work',
    'Travel/vacation',
    'Childcare responsibilities',
    'Other (specify below)',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill employee name (in real app, get from user session)
    // Leave empty so user can type their name
    _nameController.text = "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1d29),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a1d29),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Apply for Leave',
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Leave History - Coming Soon!'),
                  backgroundColor: Color(0xFF4c6ef5),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4c6ef5), Color(0xFF06d6a0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Leave Application',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Fill in the details to apply for leave',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(Icons.event_note, color: Colors.white, size: 24),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Employee Name
              _buildSectionTitle('Employee Details'),
              const SizedBox(height: 15),
              _buildTextFormField(
                controller: _nameController,
                label: 'Employee Name',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              // Leave Type Selection
              _buildSectionTitle('Leave Type'),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: leaveTypes.length,
                itemBuilder: (context, index) {
                  final leaveType = leaveTypes[index];
                  final isSelected = _selectedLeaveType == leaveType['name'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedLeaveType = leaveType['name'];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? leaveType['color'].withOpacity(0.2)
                            : const Color(0xFF252837),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? leaveType['color']
                              : leaveType['color'].withOpacity(0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            leaveType['icon'],
                            color: leaveType['color'],
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              leaveType['name'],
                              style: TextStyle(
                                color: isSelected ? leaveType['color'] : Colors.white,
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),

              // Date Selection
              _buildSectionTitle('Leave Duration'),
              const SizedBox(height: 15),

              // Half Day Toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF252837),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF4c6ef5).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule, color: const Color(0xFF4c6ef5)),
                    const SizedBox(width: 12),
                    const Text(
                      'Half Day Leave',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const Spacer(),
                    Switch(
                      value: _isHalfDay,
                      onChanged: (value) {
                        setState(() {
                          _isHalfDay = value;
                          if (value) {
                            _endDate = _startDate; // Same day for half day
                          }
                        });
                      },
                      activeColor: const Color(0xFF4c6ef5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // Date Selection Row
              Row(
                children: [
                  Expanded(
                    child: _buildDateSelector(
                      'Start Date',
                      _startDate,
                      Icons.calendar_today,
                          (date) {
                        setState(() {
                          _startDate = date;
                          if (_isHalfDay) {
                            _endDate = date;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  if (!_isHalfDay)
                    Expanded(
                      child: _buildDateSelector(
                        'End Date',
                        _endDate,
                        Icons.event,
                            (date) {
                          setState(() {
                            _endDate = date;
                          });
                        },
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 25),

              // Reason Selection
              _buildSectionTitle('Leave Reason'),
              const SizedBox(height: 15),
              ...commonReasons.map((reason) =>
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedReason = reason;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _selectedReason == reason
                            ? const Color(0xFF4c6ef5).withOpacity(0.2)
                            : const Color(0xFF252837),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedReason == reason
                              ? const Color(0xFF4c6ef5)
                              : const Color(0xFF4c6ef5).withOpacity(0.3),
                          width: _selectedReason == reason ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _selectedReason == reason
                                  ? const Color(0xFF4c6ef5)
                                  : Colors.transparent,
                              border: Border.all(color: const Color(0xFF4c6ef5)),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              reason,
                              style: TextStyle(
                                color: _selectedReason == reason
                                    ? const Color(0xFF4c6ef5)
                                    : Colors.white,
                                fontWeight: _selectedReason == reason
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ).toList(),

              // Custom Reason TextField (shown when "Other" is selected)
              if (_selectedReason == 'Other (specify below)') ...[
                const SizedBox(height: 15),
                _buildTextFormField(
                  controller: _customReasonController,
                  label: 'Please specify your reason',
                  icon: Icons.edit,
                  maxLines: 3,
                  validator: (value) {
                    if (_selectedReason == 'Other (specify below)' && (value == null || value.isEmpty)) {
                      return 'Please specify your reason';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 30),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _submitLeaveApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4c6ef5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Submit Application',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      style: TextStyle(
        color: enabled ? Colors.white : Colors.white70,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: const Color(0xFF4c6ef5)),
        filled: true,
        fillColor: enabled ? const Color(0xFF252837) : const Color(0xFF1a1d29),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF4c6ef5).withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF4c6ef5).withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4c6ef5), width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDateSelector(String label, DateTime? date, IconData icon, Function(DateTime) onDateSelected) {
    return GestureDetector(
      onTap: () => _selectDate(context, onDateSelected),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF252837),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: date != null
                ? const Color(0xFF06d6a0)
                : const Color(0xFF06d6a0).withOpacity(0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF06d6a0), size: 18),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              date != null
                  ? '${date.day}/${date.month}/${date.year}'
                  : 'Select Date',
              style: TextStyle(
                color: date != null ? Colors.white : Colors.white60,
                fontSize: 14,
                fontWeight: date != null ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, Function(DateTime) onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4c6ef5),
              onPrimary: Colors.white,
              surface: Color(0xFF252837),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  void _submitLeaveApplication() {
    if (_formKey.currentState!.validate()) {
      // Validate required fields
      if (_nameController.text.trim().isEmpty) {
        _showErrorSnackBar('Please enter your name');
        return;
      }

      if (_selectedLeaveType.isEmpty) {
        _showErrorSnackBar('Please select a leave type');
        return;
      }

      if (_startDate == null) {
        _showErrorSnackBar('Please select start date');
        return;
      }

      if (!_isHalfDay && _endDate == null) {
        _showErrorSnackBar('Please select end date');
        return;
      }

      if (_selectedReason.isEmpty) {
        _showErrorSnackBar('Please select a reason for leave');
        return;
      }

      // Calculate leave duration
      int leaveDays = 1;
      if (!_isHalfDay && _endDate != null) {
        leaveDays = _endDate!.difference(_startDate!).inDays + 1;
      } else if (_isHalfDay) {
        leaveDays = 0; // Half day
      }

      // Show success dialog
      _showSuccessDialog(leaveDays);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFf72585),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog(int leaveDays) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF252837),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF06d6a0).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Color(0xFF06d6a0)),
              ),
              const SizedBox(width: 12),
              const Text(
                'Application Submitted!',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your leave application has been submitted successfully.',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a1d29),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Leave Type: $_selectedLeaveType', style: const TextStyle(color: Colors.white70)),
                    Text('Duration: ${_isHalfDay ? "Half Day" : "$leaveDays day(s)"}', style: const TextStyle(color: Colors.white70)),
                    Text('Start Date: ${_startDate!.day}/${_startDate!.month}/${_startDate!.year}', style: const TextStyle(color: Colors.white70)),
                    if (!_isHalfDay)
                      Text('End Date: ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to dashboard
              },
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF4c6ef5), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}