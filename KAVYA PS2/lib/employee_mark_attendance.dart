import 'package:flutter/material.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> with TickerProviderStateMixin {
  bool isCheckedIn = false;
  DateTime? checkInTime;
  DateTime? checkOutTime;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Mock data for attendance history
  List<AttendanceRecord> attendanceHistory = [
    AttendanceRecord(
      date: DateTime.now().subtract(const Duration(days: 1)),
      checkIn: DateTime.now().subtract(const Duration(days: 1, hours: 15)),
      checkOut: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
      status: 'Present',
    ),
    AttendanceRecord(
      date: DateTime.now().subtract(const Duration(days: 2)),
      checkIn: DateTime.now().subtract(const Duration(days: 2, hours: 15, minutes: 10)),
      checkOut: DateTime.now().subtract(const Duration(days: 2, hours: 6, minutes: 5)),
      status: 'Present',
    ),
    AttendanceRecord(
      date: DateTime.now().subtract(const Duration(days: 3)),
      checkIn: null,
      checkOut: null,
      status: 'Absent',
    ),
    AttendanceRecord(
      date: DateTime.now().subtract(const Duration(days: 4)),
      checkIn: DateTime.now().subtract(const Duration(days: 4, hours: 14, minutes: 45)),
      checkOut: DateTime.now().subtract(const Duration(days: 4, hours: 6, minutes: 15)),
      status: 'Late',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Start pulse animation
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String get currentDateString {
    final now = DateTime.now();
    final weekday = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'][now.weekday % 7];
    final month = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][now.month - 1];
    return '$weekday, ${now.day} $month ${now.year}';
  }

  String get currentTimeString {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF06d6a0);
      case 'Late':
        return const Color(0xFFffd60a);
      case 'Absent':
        return const Color(0xFFf72585);
      default:
        return const Color(0xFF6c757d);
    }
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
          'Attendance',
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Calendar View - Coming Soon!'),
                  backgroundColor: Color(0xFF4c6ef5),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Date & Time Card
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.today, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          currentDateString,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.white70, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Current Time: $currentTimeString',
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Check In/Out Section
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: const Color(0xFF252837),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isCheckedIn
                      ? const Color(0xFFf72585).withOpacity(0.3)
                      : const Color(0xFF06d6a0).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  // Status Text
                  Text(
                    isCheckedIn ? 'You are checked in' : 'Ready to check in?',
                    style: TextStyle(
                      color: isCheckedIn ? const Color(0xFFf72585) : const Color(0xFF06d6a0),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Check In/Out Button
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: isCheckedIn ? 1.0 : _pulseAnimation.value,
                        child: GestureDetector(
                          onTap: _toggleAttendance,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: isCheckedIn
                                    ? [const Color(0xFFf72585), const Color(0xFFff6b6b)]
                                    : [const Color(0xFF06d6a0), const Color(0xFF4cc9f0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isCheckedIn
                                      ? const Color(0xFFf72585)
                                      : const Color(0xFF06d6a0)).withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isCheckedIn ? Icons.logout : Icons.login,
                                  color: Colors.white,
                                  size: 32,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isCheckedIn ? 'Check Out' : 'Check In',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Time Display
                  if (checkInTime != null || checkOutTime != null) ...[
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a1d29),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          if (checkInTime != null)
                            Row(
                              children: [
                                const Icon(Icons.login, color: Color(0xFF06d6a0), size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Check In: ${_formatTime(checkInTime!)}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          if (checkInTime != null && checkOutTime != null)
                            const SizedBox(height: 8),
                          if (checkOutTime != null)
                            Row(
                              children: [
                                const Icon(Icons.logout, color: Color(0xFFf72585), size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Check Out: ${_formatTime(checkOutTime!)}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          if (checkInTime != null && checkOutTime != null) ...[
                            const SizedBox(height: 8),
                            const Divider(color: Colors.white24),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.schedule, color: Color(0xFF4c6ef5), size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Total Hours: ${_calculateWorkingHours()}',
                                  style: const TextStyle(
                                    color: Color(0xFF4c6ef5),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Today's Status
            Row(
              children: [
                Expanded(
                  child: _buildStatusCard(
                    'Status',
                    isCheckedIn ? 'Checked In' : (checkOutTime != null ? 'Checked Out' : 'Not Checked In'),
                    Icons.person_outline,
                    isCheckedIn ? const Color(0xFF06d6a0) : (checkOutTime != null ? const Color(0xFF4c6ef5) : const Color(0xFF6c757d)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatusCard(
                    'Break Time',
                    '00:30',
                    Icons.coffee,
                    const Color(0xFFffd60a),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Recent Attendance History
            Row(
              children: [
                const Text(
                  'Recent Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Full History - Coming Soon!'),
                        backgroundColor: Color(0xFF4c6ef5),
                      ),
                    );
                  },
                  child: const Text(
                    'View All',
                    style: TextStyle(color: Color(0xFF4c6ef5)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Attendance History List
            ...attendanceHistory.take(4).map((record) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF252837),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: getStatusColor(record.status).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: getStatusColor(record.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDate(record.date),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (record.checkIn != null && record.checkOut != null)
                          Text(
                            '${_formatTime(record.checkIn!)} - ${_formatTime(record.checkOut!)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          )
                        else if (record.checkIn != null)
                          Text(
                            'Check In: ${_formatTime(record.checkIn!)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          )
                        else
                          const Text(
                            'No attendance recorded',
                            style: TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: getStatusColor(record.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      record.status,
                      style: TextStyle(
                        color: getStatusColor(record.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _toggleAttendance() {
    setState(() {
      if (!isCheckedIn) {
        // Check In
        isCheckedIn = true;
        checkInTime = DateTime.now();
        checkOutTime = null;
        _pulseController.stop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text('Checked in at ${_formatTime(checkInTime!)}'),
              ],
            ),
            backgroundColor: const Color(0xFF06d6a0),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Check Out
        isCheckedIn = false;
        checkOutTime = DateTime.now();
        _pulseController.repeat(reverse: true);

        _showCheckOutDialog();
      }
    });
  }

  void _showCheckOutDialog() {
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
                  color: const Color(0xFF4c6ef5).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Color(0xFF4c6ef5)),
              ),
              const SizedBox(width: 12),
              const Text(
                'Checked Out Successfully!',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
          content: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1a1d29),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Check Out Time: ${_formatTime(checkOutTime!)}',
                    style: const TextStyle(color: Colors.white70)),
                Text('Total Working Hours: ${_calculateWorkingHours()}',
                    style: const TextStyle(color: Color(0xFF4c6ef5), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (date.day == today.day && date.month == today.month && date.year == today.year) {
      return 'Today';
    } else if (date.day == yesterday.day && date.month == yesterday.month && date.year == yesterday.year) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _calculateWorkingHours() {
    if (checkInTime != null && checkOutTime != null) {
      final duration = checkOutTime!.difference(checkInTime!);
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      return '${hours}h ${minutes}m';
    }
    return '0h 0m';
  }
}

class AttendanceRecord {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String status;

  AttendanceRecord({
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
  });
}