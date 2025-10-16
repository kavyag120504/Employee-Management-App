// lib/screens/auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/employee_service.dart';
import '../main.dart';
import '../dashboard_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Handle connection errors
        if (snapshot.hasError) {
          return _buildErrorScreen(
            'Authentication Error',
            'Something went wrong with authentication. Please restart the app.',
            context,
          );
        }

        // Show loading while waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen('Checking authentication...');
        }

        // User is not signed in
        if (snapshot.data == null) {
          return _buildAuthScreen(context);
        }

        // User is signed in - fetch their profile and show dashboard
        return _ProfileLoader(user: snapshot.data!);
      },
    );
  }

  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C28),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Colors.blue,
              strokeWidth: 3,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String title, String message, BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C28),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // Restart the app or navigate to main screen
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const AuthWrapper()),
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthScreen(BuildContext context) {
    try {
      return const AuthScreen();
    } catch (e) {
      debugPrint('Error building AuthScreen: $e');
      return _buildErrorScreen(
        'App Error',
        'Unable to load authentication screen. Please restart the app.',
        context,
      );
    }
  }
}

class _ProfileLoader extends StatefulWidget {
  final User user;

  const _ProfileLoader({required this.user});

  @override
  State<_ProfileLoader> createState() => _ProfileLoaderState();
}

class _ProfileLoaderState extends State<_ProfileLoader> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _getUserProfile(context, widget.user.uid),
      builder: (context, profileSnapshot) {
        // Handle errors
        if (profileSnapshot.hasError) {
          debugPrint('Profile fetch error: ${profileSnapshot.error}');
          return const _ProfileSetupScreen();
        }

        // Show loading
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }

        // Profile not found - redirect to setup
        if (profileSnapshot.data == null) {
          return const _ProfileSetupScreen();
        }

        // Profile found - build dashboard
        return _buildDashboard(profileSnapshot.data!);
      },
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: Color(0xFF0B0C28),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.blue),
            SizedBox(height: 16),
            Text(
              'Loading your profile...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(Map<String, dynamic> profile) {
    try {
      return DashboardScreen(
        role: _safeStringExtraction(profile['role'], 'Employee'),
        name: _safeStringExtraction(profile['fullName'],
            widget.user.displayName ?? widget.user.email ?? 'User'),
        email: widget.user.email ?? 'No Email',
        employeeData: profile,
      );
    } catch (e) {
      debugPrint('Error building dashboard: $e');
      return const _ProfileSetupScreen();
    }
  }

  String _safeStringExtraction(dynamic value, String fallback) {
    if (value == null) return fallback;
    final stringValue = value.toString().trim();
    return stringValue.isEmpty ? fallback : stringValue;
  }

  Future<Map<String, dynamic>?> _getUserProfile(BuildContext context, String uid) async {
    try {
      if (!mounted) return null;

      final employeeService = context.read<EmployeeService>();
      final result = await employeeService.getEmployeeProfile(uid);

      if (!mounted) return null;

      return result.success ? result.data : null;
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      return null;
    }
  }
}

class _ProfileSetupScreen extends StatefulWidget {
  const _ProfileSetupScreen();

  @override
  State<_ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<_ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _disposed = false;

  // Controllers
  late final TextEditingController _fullNameController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _phoneController;
  late final TextEditingController _positionController;

  String _selectedRole = 'Employee';
  String _selectedDepartment = 'IT';

  static const List<String> _roles = ['Employee', 'Manager', 'Admin'];
  static const List<String> _departments = [
    'IT', 'HR', 'Finance', 'Marketing', 'Operations', 'Sales'
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    try {
      _fullNameController = TextEditingController();
      _employeeIdController = TextEditingController();
      _phoneController = TextEditingController();
      _positionController = TextEditingController();
    } catch (e) {
      debugPrint('Error initializing controllers: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C28),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildProfileForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
      ),
      constraints: const BoxConstraints(maxWidth: 400),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            ..._buildFormFields(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(
          Icons.person_add,
          size: 64,
          color: Colors.blue,
        ),
        SizedBox(height: 16),
        Text(
          'Complete Your Profile',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Please provide your details to continue',
          style: TextStyle(color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  List<Widget> _buildFormFields() {
    return [
      _buildTextField(
        controller: _fullNameController,
        label: 'Full Name',
        icon: Icons.person,
        validator: _validateFullName,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _employeeIdController,
        label: 'Employee ID',
        icon: Icons.badge,
        validator: _validateEmployeeId,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _phoneController,
        label: 'Phone Number',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        validator: _validatePhone,
      ),
      const SizedBox(height: 16),
      _buildDropdown(
        value: _selectedRole,
        items: _roles,
        onChanged: _onRoleChanged,
        label: 'Role',
        icon: Icons.work,
      ),
      const SizedBox(height: 16),
      _buildDropdown(
        value: _selectedDepartment,
        items: _departments,
        onChanged: _onDepartmentChanged,
        label: 'Department',
        icon: Icons.business,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _positionController,
        label: 'Position/Designation',
        icon: Icons.assignment_ind,
        validator: _validatePosition,
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      enabled: !_isLoading,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        filled: true,
        fillColor: const Color(0xFFF1F4F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required String label,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: _isLoading ? null : onChanged,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: _isLoading ? null : _signOut,
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Text(
              'Complete Setup',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Validation methods
  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Full name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Full name must be less than 50 characters';
    }
    return null;
  }

  String? _validateEmployeeId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your employee ID';
    }
    if (value.trim().length < 3) {
      return 'Employee ID must be at least 3 characters';
    }
    if (value.trim().length > 20) {
      return 'Employee ID must be less than 20 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }
    // Remove spaces, dashes, and parentheses for validation
    final cleanPhone = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleanPhone.length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? _validatePosition(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your position';
    }
    if (value.trim().length < 2) {
      return 'Position must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Position must be less than 50 characters';
    }
    return null;
  }

  // Event handlers
  void _onRoleChanged(String? value) {
    if (value != null && !_disposed) {
      setState(() {
        _selectedRole = value;
      });
    }
  }

  void _onDepartmentChanged(String? value) {
    if (value != null && !_disposed) {
      setState(() {
        _selectedDepartment = value;
      });
    }
  }

  Future<void> _saveProfile() async {
    try {
      if (_disposed || !mounted) return;

      if (!_formKey.currentState!.validate()) return;

      if (!mounted) return;

      setState(() {
        _isLoading = true;
      });

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnackBar('No user found. Please sign in again.');
        return;
      }

      if (!mounted) return;

      final employeeService = context.read<EmployeeService>();

      final employeeData = {
        'fullName': _fullNameController.text.trim(),
        'employeeId': _employeeIdController.text.trim(),
        'email': user.email ?? '',
        'phoneNumber': _phoneController.text.trim(),
        'role': _selectedRole,
        'department': _selectedDepartment,
        'position': _positionController.text.trim(),
        'joinDate': DateTime.now().toIso8601String(),
        'isAdmin': _selectedRole == 'Admin',
        'isActive': true,
        'leaveBalance': 30, // Default leave balance
      };

      final result = await employeeService.createEmployeeProfile(employeeData);

      if (!mounted || _disposed) return;

      if (result.success) {
        _showSnackBar('Profile created successfully!', isError: false);
        // The AuthWrapper will automatically detect the profile and redirect
      } else {
        _showSnackBar(result.message ?? 'Failed to create profile');
      }
    } catch (e) {
      debugPrint('Error saving profile: $e');
      if (mounted && !_disposed) {
        _showSnackBar('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted && !_disposed) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    try {
      if (!mounted || _disposed) return;

      final authService = context.read<AuthService>();
      await authService.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
      if (mounted && !_disposed) {
        _showSnackBar('Error signing out. Please try again.');
      }
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted || _disposed) return;

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      debugPrint('Error showing snackbar: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    try {
      _fullNameController.dispose();
      _employeeIdController.dispose();
      _phoneController.dispose();
      _positionController.dispose();
    } catch (e) {
      debugPrint('Error disposing controllers: $e');
    }
    super.dispose();
  }
}