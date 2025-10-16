import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/employee_service.dart';
import 'screens/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ProxyProvider<AuthService, EmployeeService>(
          update: (context, authService, previous) => EmployeeService(authService),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Employee Management System',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF0B0C28),
          primaryColor: Colors.blue,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool isLogin = true;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Controllers for login
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Controllers for signup
  final TextEditingController signupEmailController = TextEditingController();
  final TextEditingController signupPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController positionController = TextEditingController();

  String selectedRole = 'Employee';
  String selectedDepartment = 'IT';

  final List<String> roles = ['Employee', 'Manager', 'Admin'];
  final List<String> departments = ['IT', 'HR', 'Finance', 'Marketing', 'Operations', 'Sales'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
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
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo and Header
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: const Icon(
                      Icons.business_center,
                      size: 40,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Employee Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isLogin ? 'Sign in to continue' : 'Create your account',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),

                  // Toggle Buttons
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _toggleAuthMode(true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isLogin ? Colors.blue : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Login',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isLogin ? Colors.white : Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _toggleAuthMode(false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !isLogin ? Colors.blue : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Sign Up',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: !isLogin ? Colors.white : Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Forms
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: isLogin ? _buildLoginForm() : _buildSignupForm(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      key: const ValueKey('login'),
      children: [
        // Email Field
        _buildTextField(
          controller: emailController,
          hintText: 'Email',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),

        // Password Field
        _buildTextField(
          controller: passwordController,
          hintText: 'Password',
          icon: Icons.lock,
          obscureText: true,
        ),

        const SizedBox(height: 12),

        // Demo Credentials Info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demo Credentials (or create new account):',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Admin: admin@company.com / 123456',
                style: TextStyle(color: Colors.black54, fontSize: 11),
              ),
              Text(
                'Employee: employee@company.com / 123456',
                style: TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _showForgotPasswordDialog,
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Login Button
        _buildActionButton('Login', _handleLogin),
      ],
    );
  }

  Widget _buildSignupForm() {
    return Column(
      key: const ValueKey('signup'),
      children: [
        // Full Name
        _buildTextField(
          controller: fullNameController,
          hintText: 'Full Name',
          icon: Icons.person,
        ),
        const SizedBox(height: 16),

        // Employee ID
        _buildTextField(
          controller: employeeIdController,
          hintText: 'Employee ID',
          icon: Icons.badge,
        ),
        const SizedBox(height: 16),

        // Email
        _buildTextField(
          controller: signupEmailController,
          hintText: 'Email',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        // Phone
        _buildTextField(
          controller: phoneController,
          hintText: 'Phone Number',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        // Role Dropdown
        _buildDropdown(
          value: selectedRole,
          items: roles,
          onChanged: (value) => setState(() => selectedRole = value!),
          hint: 'Select Role',
          icon: Icons.work,
        ),
        const SizedBox(height: 16),

        // Department Dropdown
        _buildDropdown(
          value: selectedDepartment,
          items: departments,
          onChanged: (value) => setState(() => selectedDepartment = value!),
          hint: 'Select Department',
          icon: Icons.business,
        ),
        const SizedBox(height: 16),

        // Position
        _buildTextField(
          controller: positionController,
          hintText: 'Position/Designation',
          icon: Icons.assignment_ind,
        ),
        const SizedBox(height: 16),

        // Password
        _buildTextField(
          controller: signupPasswordController,
          hintText: 'Password (min 6 characters)',
          icon: Icons.lock,
          obscureText: true,
        ),
        const SizedBox(height: 16),

        // Confirm Password
        _buildTextField(
          controller: confirmPasswordController,
          hintText: 'Confirm Password',
          icon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 24),

        // Signup Button
        _buildActionButton('Create Account', _handleSignup),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: Colors.black87, // Fixed text color
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Colors.black54, // Fixed hint text color
        ),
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
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        style: const TextStyle(
          color: Colors.black87, // Fixed dropdown text color
          fontSize: 16,
        ),
        decoration: InputDecoration(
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
        dropdownColor: Colors.white, // Fixed dropdown menu background
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: const TextStyle(
                color: Colors.black87, // Fixed dropdown item text color
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        onPressed: _isLoading ? null : onPressed,
        child: _isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Text(
          text,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }

  void _toggleAuthMode(bool loginMode) {
    if (isLogin != loginMode) {
      setState(() {
        isLogin = loginMode;
      });
      _animationController.reset();
      _animationController.forward();
    }
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // Validate input
    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Please enter email and password');
      return;
    }

    if (!_isValidEmail(email)) {
      _showSnackBar('Please enter a valid email address');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = context.read<AuthService>();
      final result = await authService.signInWithEmailAndPassword(email, password);

      if (!mounted) return;

      if (result.success) {
        // AuthWrapper will automatically handle navigation
        _showSnackBar('Login successful!', isError: false);
      } else {
        _showSnackBar(result.message ?? 'Login failed');
      }
    } catch (e) {
      print('Error during login: $e');
      _showSnackBar('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleSignup() async {
    // Validate all fields
    if (!_validateSignupFields()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = context.read<AuthService>();
      final employeeService = context.read<EmployeeService>();

      // Create Firebase user
      final authResult = await authService.createUserWithEmailAndPassword(
        signupEmailController.text.trim(),
        signupPasswordController.text.trim(),
      );

      if (!mounted) return;

      if (authResult.success) {
        // Create employee profile
        final employeeData = {
          'fullName': fullNameController.text.trim(),
          'employeeId': employeeIdController.text.trim(),
          'email': signupEmailController.text.trim(),
          'phoneNumber': phoneController.text.trim(),
          'role': selectedRole,
          'department': selectedDepartment,
          'position': positionController.text.trim(),
          'joinDate': DateTime.now().toIso8601String(),
          'isAdmin': selectedRole == 'Admin',
        };

        final profileResult = await employeeService.createEmployeeProfile(employeeData);

        if (profileResult.success) {
          _showSnackBar('Account created successfully!', isError: false);
          _clearSignupForms();
          // AuthWrapper will handle navigation automatically
        } else {
          _showSnackBar(profileResult.message ?? 'Failed to create profile');
          // Delete the user if profile creation failed
          await authService.deleteCurrentUser();
        }
      } else {
        _showSnackBar(authResult.message ?? 'Failed to create account');
      }
    } catch (e) {
      print('Error during signup: $e');
      _showSnackBar('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _validateSignupFields() {
    if (fullNameController.text.trim().isEmpty) {
      _showSnackBar('Please enter your full name');
      return false;
    }
    if (employeeIdController.text.trim().isEmpty) {
      _showSnackBar('Please enter employee ID');
      return false;
    }
    if (signupEmailController.text.trim().isEmpty) {
      _showSnackBar('Please enter email address');
      return false;
    }
    if (!_isValidEmail(signupEmailController.text.trim())) {
      _showSnackBar('Please enter a valid email address');
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      _showSnackBar('Please enter phone number');
      return false;
    }
    if (positionController.text.trim().isEmpty) {
      _showSnackBar('Please enter your position');
      return false;
    }
    if (signupPasswordController.text.trim().isEmpty) {
      _showSnackBar('Please enter password');
      return false;
    }
    if (signupPasswordController.text.length < 6) {
      _showSnackBar('Password must be at least 6 characters');
      return false;
    }
    if (signupPasswordController.text != confirmPasswordController.text) {
      _showSnackBar('Passwords do not match');
      return false;
    }
    return true;
  }

  void _clearSignupForms() {
    fullNameController.clear();
    employeeIdController.clear();
    signupEmailController.clear();
    phoneController.clear();
    positionController.clear();
    signupPasswordController.clear();
    confirmPasswordController.clear();
    setState(() {
      selectedRole = 'Employee';
      selectedDepartment = 'IT';
    });
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    bool isResetting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Reset Password',
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your email address to receive password reset instructions',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(
                  color: Colors.black87, // Fixed text color for dialog
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  hintText: 'Email',
                  hintStyle: const TextStyle(
                    color: Colors.black54, // Fixed hint text color for dialog
                  ),
                  prefixIcon: const Icon(Icons.email, color: Colors.blue),
                  filled: true,
                  fillColor: const Color(0xFFF1F4F8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isResetting ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: isResetting ? null : () async {
                final email = resetEmailController.text.trim();
                if (email.isEmpty || !_isValidEmail(email)) {
                  _showSnackBar('Please enter a valid email address');
                  return;
                }

                setDialogState(() {
                  isResetting = true;
                });

                try {
                  final authService = context.read<AuthService>();
                  final result = await authService.sendPasswordResetEmail(email);

                  if (result.success) {
                    _showSnackBar('Password reset email sent!', isError: false);
                    Navigator.pop(context);
                  } else {
                    _showSnackBar(result.message ?? 'Failed to send reset email');
                  }
                } catch (e) {
                  _showSnackBar('Something went wrong. Please try again.');
                } finally {
                  setDialogState(() {
                    isResetting = false;
                  });
                }
              },
              child: isResetting
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text(
                'Send Reset Email',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();
    confirmPasswordController.dispose();
    fullNameController.dispose();
    employeeIdController.dispose();
    phoneController.dispose();
    positionController.dispose();
    super.dispose();
  }
}