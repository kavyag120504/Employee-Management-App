import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/employee_service.dart';
import '../models/employee.dart';
import '../models/leave_request.dart';

class LeaveApplicationScreen extends StatefulWidget {
  const LeaveApplicationScreen({super.key});

  @override
  State<LeaveApplicationScreen> createState() => _LeaveApplicationScreenState();
}

class _LeaveApplicationScreenState extends State<LeaveApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customReasonController = TextEditingController();
  late EmployeeService _employeeService;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedLeaveType = '';
  String _selectedReason = '';
  bool _isHalfDay = false;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Employee? _currentEmployee;
  String? _error;

  final List<Map<String, dynamic>> leaveTypes = [
    {'name': 'Sick Leave', 'icon': Icons.local_hospital, 'color': Color(0xFFf72585)},
    {'name': 'Casual Leave', 'icon': Icons.beach_access, 'color': Color(0xFF06d6a0)},
    {'name': 'Annual Leave', 'icon': Icons.person, 'color': Color(0xFF4c6ef5)},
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeService();
    });
  }

  void _initializeService() {
    final authService = context.read<AuthService>();
    _employeeService = EmployeeService(authService);
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final authService = context.read<AuthService>();
      final currentUser = authService.currentUser;

      if (currentUser == null) {
        throw Exception('No user logged in');
      }

      final employee = await _employeeService.getEmployeeByUid(currentUser.uid);

      if (employee == null) {
        throw Exception('Employee profile not found');
      }

      setState(() {
        _currentEmployee = employee;
        _nameController.text = employee.fullName;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load employee data: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF1a1d29),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFF4c6ef5)),
              SizedBox(height: 16),
              Text(
                'Loading employee data...',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _currentEmployee == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1a1d29),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Failed to load employee data',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadEmployeeData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4c6ef5),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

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
                  content: Text('Navigate to Leave History screen'),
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
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(Icons.event_note, color: Colors.white, size: 24),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Employee Details
              _buildSectionTitle('Employee Details'),
              const SizedBox(height: 15),
              _buildTextFormField(
                controller: _nameController,
                label: 'Employee Name',
                icon: Icons.person,
                enabled: false,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF252837),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF4c6ef5).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.badge, color: const Color(0xFF4c6ef5)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Employee ID',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          _currentEmployee!.employeeId,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Department',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          _currentEmployee!.department,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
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
                            ? leaveType['color'].withValues(alpha: 0.2)
                            : const Color(0xFF252837),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? leaveType['color']
                              : leaveType['color'].withValues(alpha: 0.3),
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
                  border: Border.all(color: const Color(0xFF4c6ef5).withValues(alpha: 0.3)),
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
                            _endDate = _startDate;
                          }
                        });
                      },
                      activeTrackColor: const Color(0xFF4c6ef5),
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
                            ? const Color(0xFF4c6ef5).withValues(alpha: 0.2)
                            : const Color(0xFF252837),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedReason == reason
                              ? const Color(0xFF4c6ef5)
                              : const Color(0xFF4c6ef5).withValues(alpha: 0.3),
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

              // Custom Reason TextField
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
                  onPressed: _isSubmitting ? null : _submitLeaveApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4c6ef5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Row(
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
          borderSide: BorderSide(color: const Color(0xFF4c6ef5).withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF4c6ef5).withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4c6ef5), width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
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
                : const Color(0xFF06d6a0).withValues(alpha: 0.3),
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

  LeaveType _parseLeaveType(String leaveTypeName) {
    switch (leaveTypeName.toLowerCase()) {
      case 'sick leave':
        return LeaveType.sick;
      case 'casual leave':
        return LeaveType.casual;
      case 'annual leave':
        return LeaveType.annual;
      case 'emergency leave':
        return LeaveType.emergency;
      case 'maternity/paternity':
        return LeaveType.maternity;
      case 'personal leave':
        return LeaveType.personal;
      default:
        return LeaveType.casual;
    }
  }

  Future<void> _submitLeaveApplication() async {
    if (_formKey.currentState!.validate()) {
      // Validate required fields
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

      // Validate end date is after start date
      if (!_isHalfDay && _endDate != null && _endDate!.isBefore(_startDate!)) {
        _showErrorSnackBar('End date cannot be before start date');
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      try {
        // Calculate leave duration
        int leaveDays = 1;
        DateTime endDate = _startDate!;

        if (!_isHalfDay && _endDate != null) {
          leaveDays = _endDate!.difference(_startDate!).inDays + 1;
          endDate = _endDate!;
        }

        // Prepare reason text
        String reason = _selectedReason;
        if (_selectedReason == 'Other (specify below)') {
          reason = _customReasonController.text.trim();
        }

        // Create leave request data map for submission
        final leaveRequestData = {
          'employeeId': _currentEmployee!.id,
          'employeeName': _currentEmployee!.fullName,
          'employeeEmail': _currentEmployee!.email,
          'department': _currentEmployee!.department,
          'leaveType': _selectedLeaveType,
          // Store as Firestore Timestamps for querying and rules
          'startDate': Timestamp.fromDate(_startDate!),
          'endDate': Timestamp.fromDate(endDate),
          'reason': reason,
          'isHalfDay': _isHalfDay,
          'totalDays': _isHalfDay ? 0.5 : leaveDays.toDouble(),
          'status': 'pending',
          // requestDate/createdAt/updatedAt are set in service via serverTimestamp
          'adminComments': '',
          'reviewedBy': '',
        };

        // Submit to Firebase
        final result = await _employeeService.createLeaveRequest(leaveRequestData);

        setState(() {
          _isSubmitting = false;
        });

        if (result.success) {
          // Create LeaveRequest object for display
          final leaveRequest = LeaveRequest(
            id: result.data['id'] ?? '',
            employeeId: _currentEmployee!.id,
            employeeName: _currentEmployee!.fullName,
            employeeEmail: _currentEmployee!.email,
            department: _currentEmployee!.department,
            leaveType: _parseLeaveType(_selectedLeaveType),
            startDate: _startDate!,
            endDate: endDate,
            reason: reason,
            isHalfDay: _isHalfDay,
            totalDays: _isHalfDay ? 0.5 : leaveDays.toDouble(),
            status: LeaveStatus.pending,
            submittedDate: DateTime.now(),
            adminComments: '',
            reviewedBy: '',
            reviewedDate: null,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            requestDate: DateTime.now(),
          );

          _showSuccessDialog(leaveRequest);
        } else {
          throw Exception(result.message ?? 'Failed to submit leave request');
        }

      } catch (e) {
        setState(() {
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit leave request: $e'),
            backgroundColor: const Color(0xFFf72585),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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

  void _showSuccessDialog(LeaveRequest leaveRequest) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF252837),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF06d6a0).withValues(alpha: 0.2),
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
              const Text(
                'Your leave application has been submitted successfully and is pending approval.',
                style: TextStyle(color: Colors.white70),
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
                    Text('Leave Type: ${leaveRequest.leaveType.displayName}',
                        style: const TextStyle(color: Colors.white70)),
                    Text('Duration: ${leaveRequest.isHalfDay ? "Half Day" : "${leaveRequest.totalDays.toInt()} day(s)"}',
                        style: const TextStyle(color: Colors.white70)),
                    Text('Start Date: ${leaveRequest.startDate.day}/${leaveRequest.startDate.month}/${leaveRequest.startDate.year}',
                        style: const TextStyle(color: Colors.white70)),
                    if (!leaveRequest.isHalfDay)
                      Text('End Date: ${leaveRequest.endDate.day}/${leaveRequest.endDate.month}/${leaveRequest.endDate.year}',
                          style: const TextStyle(color: Colors.white70)),
                    Text('Status: ${leaveRequest.status.displayName}',
                        style: const TextStyle(color: Color(0xFFffd60a))),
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

  @override
  void dispose() {
    _nameController.dispose();
    _customReasonController.dispose();
    super.dispose();
  }
}