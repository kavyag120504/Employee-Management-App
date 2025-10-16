import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/employee_service.dart';
import '../models/dashboard_stats.dart';
import '../models/leave_request.dart';
import 'department_management_screen.dart';
import 'document_upload_screen.dart';
import 'employee_apply_leave.dart';
import 'employee_leavehistory_screen.dart';
import 'employee_management_screen.dart';
import 'employee_mark_attendance.dart';
import 'employee_profile_screen.dart';
import 'leave_approval_screen.dart';
import 'employee_attendance.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  final String name;
  final String email;
  final Map<String, dynamic> employeeData;

  const DashboardScreen({
    super.key,
    required this.role,
    required this.name,
    required this.email,
    required this.employeeData,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  EmployeeService? _employeeService;
  DashboardStats? _dashboardStats;
  List<LeaveRequest> _recentLeaveRequests = [];
  bool _isLoading = true;
  String? _error;
  bool _disposed = false;

  // Safe getters for employee data
  bool get _isAdmin {
    try {
      return widget.employeeData['isAdmin'] == true ||
          widget.role.toLowerCase() == 'admin';
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      return false;
    }
  }

  String get _employeeName {
    try {
      return widget.employeeData['fullName']?.toString() ??
          (widget.name.isNotEmpty ? widget.name : 'User');
    } catch (e) {
      debugPrint('Error getting employee name: $e');
      return 'User';
    }
  }

  String get _employeeEmail {
    try {
      return widget.employeeData['email']?.toString() ??
          (widget.email.isNotEmpty ? widget.email : 'No Email');
    } catch (e) {
      debugPrint('Error getting employee email: $e');
      return 'No Email';
    }
  }

  String get _employeeRole {
    try {
      return widget.employeeData['role']?.toString() ??
          (widget.role.isNotEmpty ? widget.role : 'Employee');
    } catch (e) {
      debugPrint('Error getting employee role: $e');
      return 'Employee';
    }
  }

  String get _employeeDepartment {
    try {
      return widget.employeeData['department']?.toString() ?? 'Unknown';
    } catch (e) {
      debugPrint('Error getting employee department: $e');
      return 'Unknown';
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  void _initializeServices() {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_disposed) {
          final authService = context.read<AuthService>();
          _employeeService = EmployeeService(authService);
          _loadDashboardData();
        }
      });
    } catch (e) {
      debugPrint('Error initializing services: $e');
      if (mounted && !_disposed) {
        setState(() {
          _error = 'Failed to initialize dashboard services';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadDashboardData() async {
    if (_disposed || !mounted) return;

    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      if (_employeeService == null) {
        throw Exception('Employee service not initialized');
      }

      DashboardStats? stats;
      List<LeaveRequest> recentLeaves = [];

      // Load data based on role
      if (_isAdmin) {
        final statsResult = await _employeeService!.getDashboardStats();
        if (statsResult.success && statsResult.data != null) {
          final statsData = statsResult.data as Map<String, dynamic>;
          stats = DashboardStats.fromMap(statsData);
        }

        final leavesResult = await _employeeService!.getAllLeaveRequests();
        if (leavesResult.success && leavesResult.data != null) {
          final leaveData = leavesResult.data as List<dynamic>;
          recentLeaves = leaveData
              .take(5)
              .map((data) {
            final leaveMap = data as Map<String, dynamic>;
            return LeaveRequest.fromMap(leaveMap['id'] ?? '', leaveMap);
          })
              .toList();
        }
      } else {
        // Employee specific data
        final leavesResult = await _employeeService!.getUserLeaveRequests();
        if (leavesResult.success && leavesResult.data != null) {
          final leaveData = leavesResult.data as List<dynamic>;
          recentLeaves = leaveData
              .take(5)
              .map((data) {
            final leaveMap = data as Map<String, dynamic>;
            return LeaveRequest.fromMap(leaveMap['id'] ?? '', leaveMap);
          })
              .toList();
        }
      }

      if (mounted && !_disposed) {
        setState(() {
          _dashboardStats = stats ?? DashboardStats.empty();
          _recentLeaveRequests = recentLeaves;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
      if (mounted && !_disposed) {
        setState(() {
          _error = 'Failed to load dashboard data: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1d29),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF1a1d29),
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        _isAdmin ? 'Admin Dashboard' : 'Employee Dashboard',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications, color: Colors.white),
          onPressed: () => _showNotifications(context),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _loadDashboardData,
        ),
        _buildProfileMenu(),
      ],
    );
  }

  Widget _buildProfileMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.person, color: Colors.white),
      color: const Color(0xFF252837),
      onSelected: _handleMenuSelection,
      itemBuilder: (BuildContext context) => [
        const PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person, color: Colors.white),
              SizedBox(width: 8),
              Text('Profile', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings, color: Colors.white),
              SizedBox(width: 8),
              Text('Settings', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: Colors.white),
              SizedBox(width: 8),
              Text('Logout', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }

  void _handleMenuSelection(String value) {
    if (!mounted || _disposed) return;

    try {
      switch (value) {
        case 'profile':
          _showProfile(context);
          break;
        case 'settings':
          _showSettings(context);
          break;
        case 'logout':
          _logout(context);
          break;
      }
    } catch (e) {
      debugPrint('Error handling menu selection: $e');
      _showErrorSnackBar('Error opening menu item');
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(),
            const SizedBox(height: 25),
            if (_isAdmin) _buildAdminContent() else _buildEmployeeContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF4c6ef5)),
          SizedBox(height: 16),
          Text(
            'Loading dashboard data...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              _error ?? 'An unknown error occurred',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDashboardData,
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

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _isAdmin
              ? [const Color(0xFF4c6ef5), const Color(0xFF7c3aed)]
              : [const Color(0xFF06d6a0), const Color(0xFF4cc9f0)],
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
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  _employeeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _employeeEmail,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  'Role: $_employeeRole',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  'Department: $_employeeDepartment',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              _isAdmin ? Icons.admin_panel_settings : Icons.person,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'System Overview',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        _buildAdminStats(),
        const SizedBox(height: 25),
        const Text(
          'Admin Controls',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        _buildAdminFeatures(),
        const SizedBox(height: 25),
        _buildRecentActivities(_getRecentAdminActivities()),
      ],
    );
  }

  Widget _buildAdminStats() {
    final stats = _dashboardStats ?? DashboardStats.empty();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Employees',
                '${stats.totalEmployees}',
                Icons.people,
                const Color(0xFF06d6a0),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildStatCard(
                'Leave Requests',
                '${stats.totalLeaveRequests}',
                Icons.event_note,
                const Color(0xFF4cc9f0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Pending Requests',
                '${stats.pendingRequests}',
                Icons.pending_actions,
                const Color(0xFFffd60a),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildStatCard(
                'Approved',
                '${stats.approvedRequests}',
                Icons.check_circle,
                const Color(0xFF06d6a0),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmployeeContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        _buildEmployeeStats(),
        const SizedBox(height: 25),
        const Text(
          'My Services',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        _buildEmployeeFeatures(),
        const SizedBox(height: 25),
        _buildRecentActivities(_getRecentEmployeeActivities()),
      ],
    );
  }

  Widget _buildEmployeeStats() {
    final leaveBalance = widget.employeeData['leaveBalance'] ?? 30;
    final pendingCount = _recentLeaveRequests
        .where((req) => req.status == LeaveStatus.pending)
        .length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Leave Balance',
                '$leaveBalance days',
                Icons.beach_access,
                const Color(0xFF06d6a0),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildStatCard(
                'My Requests',
                '${_recentLeaveRequests.length}',
                Icons.event_note,
                const Color(0xFF4cc9f0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Pending',
                '$pendingCount',
                Icons.pending,
                const Color(0xFFffd60a),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildStatCard(
                'This Month',
                '0 days', // Placeholder for attendance
                Icons.calendar_month,
                const Color(0xFFf72585),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdminFeatures() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: [
        _buildFeatureCard(
          'Employee Management',
          Icons.people_alt,
          const Color(0xFF4c6ef5),
          'Add, edit, remove employees',
              () => _safeNavigate(() => const EmployeeManagementScreen()),
        ),
        _buildFeatureCard(
          'Leave Approvals',
          Icons.approval,
          const Color(0xFF7c3aed),
          'Approve/reject requests',
              () => _safeNavigate(() => const LeaveApprovals()),
        ),
        _buildFeatureCard(
          'Department Manager',
          Icons.business,
          const Color(0xFFf72585),
          'Manage departments',
              () => _safeNavigate(() => const DepartmentManagerScreen()),
        ),
        _buildFeatureCard(
          'Attendance Reports',
          Icons.analytics,
          const Color(0xFF06d6a0),
          'View attendance analytics',
              () => _safeNavigate(() => const AttendanceAnalytics()),
        ),
        _buildFeatureCard(
          'System Reports',
          Icons.assessment,
          const Color(0xFFffd60a),
          'Generate detailed reports',
              () => _showComingSoon('System Reports'),
        ),
        _buildFeatureCard(
          'Admin Settings',
          Icons.admin_panel_settings,
          const Color(0xFF4cc9f0),
          'System configuration',
              () => _showComingSoon('Admin Settings'),
        ),
      ],
    );
  }

  Widget _buildEmployeeFeatures() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: [
        _buildFeatureCard(
          'Apply for Leave',
          Icons.event_note,
          const Color(0xFF4c6ef5),
          'Request time off',
              () => _safeNavigate(() => const LeaveApplicationScreen()),
        ),
        _buildFeatureCard(
          'My Profile',
          Icons.person_outline,
          const Color(0xFF7c3aed),
          'View & edit details',
              () => _safeNavigate(() => const ProfileScreen()),
        ),
        _buildFeatureCard(
          'Attendance',
          Icons.access_time,
          const Color(0xFF06d6a0),
          'Mark attendance',
              () => _safeNavigate(() => const AttendanceScreen()),
        ),
        _buildFeatureCard(
          'Leave History',
          Icons.history,
          const Color(0xFFf72585),
          'View past requests',
              () => _safeNavigate(() => EmployeeLeaveHistory(
            employeeName: _employeeName,
            employeeId: widget.employeeData['employeeId']?.toString() ?? '',
          )),
        ),
        _buildFeatureCard(
          'Upload Documents',
          Icons.upload_file,
          const Color(0xFFffd60a),
          'Submit certificates',
              () => _safeNavigate(() => const DocumentUploadScreen()),
        ),
        _buildFeatureCard(
          'Payslips',
          Icons.receipt_long,
          const Color(0xFF4cc9f0),
          'Download salary slips',
              () => _showComingSoon('Payslips'),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
      String title,
      IconData icon,
      Color color,
      String subtitle,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF252837),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white54, fontSize: 9),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivities(List<String> activities) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activities',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          if (activities.isEmpty)
            const Text(
              'No recent activities',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            )
          else
            ...activities.take(4).map((activity) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4c6ef5),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      activity,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }

  List<String> _getRecentAdminActivities() {
    try {
      if (_recentLeaveRequests.isEmpty) {
        return [
          'System dashboard loaded successfully',
          'Monitoring employee activities',
          'Real-time data synchronized',
          'All systems operational',
        ];
      }

      return _recentLeaveRequests
          .take(4)
          .map((request) =>
      '${request.employeeName} - ${request.leaveType.displayName} (${request.status.displayName})')
          .toList();
    } catch (e) {
      debugPrint('Error getting admin activities: $e');
      return ['Dashboard loaded successfully'];
    }
  }

  List<String> _getRecentEmployeeActivities() {
    try {
      final activities = <String>[];

      for (final request in _recentLeaveRequests.take(3)) {
        activities.add(
            '${request.leaveType.displayName} request - ${request.status.displayName}');
      }

      activities.addAll([
        'Dashboard loaded successfully',
        'Profile information synchronized',
        'System notifications checked',
      ]);

      return activities.take(4).toList();
    } catch (e) {
      debugPrint('Error getting employee activities: $e');
      return ['Dashboard loaded successfully'];
    }
  }

  void _safeNavigate(Widget Function() builder) {
    try {
      if (!mounted || _disposed) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => builder()),
      );
    } catch (e) {
      debugPrint('Navigation error: $e');
      _showErrorSnackBar('Failed to open screen');
    }
  }

  void _showComingSoon(String feature) {
    if (!mounted || _disposed) return;

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$feature - Coming Soon!'),
          backgroundColor: const Color(0xFF4cc9f0),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('Error showing coming soon message: $e');
    }
  }

  void _showNotifications(BuildContext context) {
    if (_disposed || !mounted) return;

    try {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF252837),
          title: const Text('Notifications',
              style: TextStyle(color: Colors.white)),
          content: _buildNotificationContent(),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close',
                  style: TextStyle(color: Color(0xFF4c6ef5))),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Error showing notifications: $e');
    }
  }

  Widget _buildNotificationContent() {
    final notifications = <Widget>[];

    try {
      if (_isAdmin && _dashboardStats != null && _dashboardStats!.pendingRequests > 0) {
        notifications.add(
          ListTile(
            leading: const Icon(Icons.pending_actions, color: Color(0xFFffd60a)),
            title: Text(
              '${_dashboardStats!.pendingRequests} pending leave requests',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        );
      }

      for (final request in _recentLeaveRequests.take(3)) {
        notifications.add(
          ListTile(
            leading: Icon(
              request.status == LeaveStatus.approved
                  ? Icons.check_circle
                  : Icons.pending,
              color: request.status == LeaveStatus.approved
                  ? Colors.green
                  : Colors.orange,
            ),
            title: Text(
              '${request.leaveType.displayName} - ${request.status.displayName}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        );
      }

      if (notifications.isEmpty) {
        notifications.add(
          const Text(
            'No new notifications',
            style: TextStyle(color: Colors.white70),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error building notifications: $e');
      notifications.add(
        const Text(
          'Error loading notifications',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: notifications,
    );
  }

  void _showProfile(BuildContext context) {
    _safeNavigate(() => const ProfileScreen());
  }

  void _showSettings(BuildContext context) {
    _showComingSoon('Settings');
  }

  void _logout(BuildContext context) {
    if (_disposed || !mounted) return;

    try {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF252837),
          title: const Text('Logout', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () => _performLogout(context),
              child: const Text('Logout',
                  style: TextStyle(color: Color(0xFFf72585))),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Error showing logout dialog: $e');
      _showErrorSnackBar('Error showing logout dialog');
    }
  }

  Future<void> _performLogout(BuildContext context) async {
    try {
      Navigator.pop(context); // Close dialog first

      if (!mounted || _disposed) return;

      final authService = context.read<AuthService>();
      await authService.signOut();

      if (mounted && !_disposed) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
      if (mounted && !_disposed) {
        _showErrorSnackBar('Error logging out: ${e.toString()}');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted || _disposed) return;

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error showing error snackbar: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}