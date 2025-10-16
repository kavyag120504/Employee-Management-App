import 'package:flutter/material.dart';

class EmployeeAttendance {
  final int id;
  final String name;
  final String department;
  final int presentDays;
  final int totalDays;
  final double averageHours;
  final String lastCheckIn;
  final String status;

  EmployeeAttendance({
    required this.id,
    required this.name,
    required this.department,
    required this.presentDays,
    required this.totalDays,
    required this.averageHours,
    required this.lastCheckIn,
    required this.status,
  });

  double get attendancePercentage => (presentDays / totalDays) * 100;
  double get activityPercentage => (averageHours / 8) * 100; // Assuming 8 hours workday
}

class AttendanceAnalytics extends StatefulWidget {
  const AttendanceAnalytics({Key? key}) : super(key: key);

  @override
  State<AttendanceAnalytics> createState() => _AttendanceAnalyticsState();
}

class _AttendanceAnalyticsState extends State<AttendanceAnalytics>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  List<EmployeeAttendance> employees = [
    EmployeeAttendance(
      id: 1,
      name: 'John Smith',
      department: 'Engineering',
      presentDays: 22,
      totalDays: 25,
      averageHours: 7.8,
      lastCheckIn: '09:15 AM',
      status: 'present',
    ),
    EmployeeAttendance(
      id: 2,
      name: 'Sarah Johnson',
      department: 'Marketing',
      presentDays: 24,
      totalDays: 25,
      averageHours: 8.2,
      lastCheckIn: '08:45 AM',
      status: 'present',
    ),
    EmployeeAttendance(
      id: 3,
      name: 'Mike Davis',
      department: 'Sales',
      presentDays: 20,
      totalDays: 25,
      averageHours: 6.5,
      lastCheckIn: '10:30 AM',
      status: 'late',
    ),
    EmployeeAttendance(
      id: 4,
      name: 'Emily Wilson',
      department: 'HR',
      presentDays: 25,
      totalDays: 25,
      averageHours: 8.5,
      lastCheckIn: '08:30 AM',
      status: 'present',
    ),
    EmployeeAttendance(
      id: 5,
      name: 'David Brown',
      department: 'Finance',
      presentDays: 18,
      totalDays: 25,
      averageHours: 7.2,
      lastCheckIn: 'Absent',
      status: 'absent',
    ),
    EmployeeAttendance(
      id: 6,
      name: 'Lisa Chen',
      department: 'Design',
      presentDays: 23,
      totalDays: 25,
      averageHours: 7.9,
      lastCheckIn: '09:00 AM',
      status: 'present',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'present':
        return const Color(0xFF00d4aa);
      case 'late':
        return const Color(0xFFffd93d);
      case 'absent':
        return const Color(0xFFff6b9d);
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'present':
        return 'Present';
      case 'late':
        return 'Late';
      case 'absent':
        return 'Absent';
      default:
        return 'Unknown';
    }
  }

  double get _overallAttendance {
    if (employees.isEmpty) return 0;
    return employees.map((e) => e.attendancePercentage).reduce((a, b) => a + b) / employees.length;
  }

  int get _presentCount => employees.where((e) => e.status == 'present').length;
  int get _lateCount => employees.where((e) => e.status == 'late').length;
  int get _absentCount => employees.where((e) => e.status == 'absent').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1d29),
      body: SafeArea(
        child: Column(
          children: [
            // Header with gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6366f1), Color(0xFF8b5cf6), Color(0xFFa855f7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Attendance Analytics',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Track employee attendance & activity',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.analytics, color: Colors.white, size: 24),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Overall stats
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeaderStatCard(
                            'Overall',
                            '${_overallAttendance.toStringAsFixed(1)}%',
                            Icons.trending_up,
                            const Color(0xFF00d4aa),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildHeaderStatCard(
                            'Present',
                            _presentCount.toString(),
                            Icons.check_circle,
                            const Color(0xFF00d4aa),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildHeaderStatCard(
                            'Late',
                            _lateCount.toString(),
                            Icons.schedule,
                            const Color(0xFFffd93d),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            'Today\'s Attendance',
                            '${employees.length - _absentCount}/${employees.length}',
                            Icons.today,
                            const Color(0xFF6366f1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            'Avg Work Hours',
                            '${(employees.map((e) => e.averageHours).reduce((a, b) => a + b) / employees.length).toStringAsFixed(1)}h',
                            Icons.access_time,
                            const Color(0xFF8b5cf6),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Employee Analytics',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Employee attendance cards
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: employees.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final employee = employees[index];
                        return _buildEmployeeCard(employee, index);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2d3d),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF3d4158),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(EmployeeAttendance employee, int index) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final slideAnimation = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Interval(index * 0.1, 1.0, curve: Curves.easeOut),
        ));

        return SlideTransition(
          position: slideAnimation,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2a2d3d),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF3d4158),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      // Employee Avatar
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366f1), Color(0xFF8b5cf6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            employee.name.split(' ').map((e) => e[0]).join(''),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Employee info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employee.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.business_center, size: 16, color: Colors.grey[400]),
                                const SizedBox(width: 6),
                                Text(
                                  employee.department,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(employee.status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(employee.status).withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _getStatusText(employee.status),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(employee.status),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          'Attendance',
                          '${employee.attendancePercentage.toStringAsFixed(1)}%',
                          employee.attendancePercentage / 100,
                          const Color(0xFF00d4aa),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatItem(
                          'Activity',
                          '${employee.activityPercentage.toStringAsFixed(1)}%',
                          employee.activityPercentage / 100,
                          const Color(0xFF6366f1),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Additional info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1d29),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF3d4158),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Days Present',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              Text(
                                '${employee.presentDays}/${employee.totalDays}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Avg Hours',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              Text(
                                '${employee.averageHours}h',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Last Check-in',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              Text(
                                employee.lastCheckIn,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String title, String value, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[400],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Container(
              height: 6,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress * _animation.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}