import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/employee_service.dart';
import '../services/auth_service.dart';
import '../models/employee.dart';

class EmployeeManagementScreen extends StatefulWidget {
  const EmployeeManagementScreen({super.key});

  @override
  State<EmployeeManagementScreen> createState() => _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EmployeeService _employeeService;

  String _selectedDepartment = 'All';
  String _searchQuery = '';
  List<Employee> _employees = [];
  bool _isLoading = true;
  String? _error;

  // Available departments
  final List<String> departments = [
    'All',
    'Information Technology',
    'Human Resources',
    'Finance',
    'Marketing',
    'Operations',
    'Sales'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _employeeService = EmployeeService(context.read<AuthService>());
    _loadEmployees();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final result = await _employeeService.getAllEmployees();
      if (result.success && result.data != null) {
        final List<dynamic> employeeData = result.data as List<dynamic>;
        final employees = employeeData.map((data) {
          final employeeMap = data as Map<String, dynamic>;
          return Employee.fromMapWithId(employeeMap, employeeMap['id'] as String);
        }).toList();

        setState(() {
          _employees = employees;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = result.message ?? 'Failed to load employees';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load employees: $e';
        _isLoading = false;
      });
    }
  }

  List<Employee> get filteredEmployees {
    return _employees.where((employee) {
      bool matchesDepartment = _selectedDepartment == 'All' ||
          employee.department == _selectedDepartment;
      bool matchesSearch = _searchQuery.isEmpty ||
          employee.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.position.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesDepartment && matchesSearch;
    }).toList();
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
          'Employee Management',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddEmployeeDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadEmployees,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () => _showMoreOptions(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF4c6ef5),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Employees'),
            Tab(text: 'Departments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEmployeesTab(),
          _buildDepartmentsTab(),
        ],
      ),
    );
  }

  Widget _buildEmployeesTab() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF4c6ef5)),
            SizedBox(height: 16),
            Text(
              'Loading employees...',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadEmployees,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4c6ef5),
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search and Filter Section
        Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Search Bar
              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search employees...',
                  hintStyle: const TextStyle(color: Colors.white60),
                  prefixIcon: const Icon(Icons.search, color: Colors.white60),
                  filled: true,
                  fillColor: const Color(0xFF252837),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 15),

              // Department Filter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF252837),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDepartment,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF252837),
                    style: const TextStyle(color: Colors.white),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
                    items: departments.map((String department) {
                      return DropdownMenuItem<String>(
                        value: department,
                        child: Text(department),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedDepartment = newValue!;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        // Employee Count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filteredEmployees.length} Employees',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.grid_view, color: Colors.white60),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.list, color: Colors.white60),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Employee List
        Expanded(
          child: filteredEmployees.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: filteredEmployees.length,
            itemBuilder: (context, index) {
              return _buildEmployeeCard(filteredEmployees[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDepartmentsTab() {
    final departmentStats = _getDepartmentStats();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Department Overview',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.2,
              ),
              itemCount: departmentStats.length,
              itemBuilder: (context, index) {
                final dept = departmentStats[index];
                return _buildDepartmentCard(dept);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(Employee employee) {
    // Generate avatar initials from full name
    String getInitials(String name) {
      List<String> names = name.split(' ');
      String initials = '';
      for (int i = 0; i < names.length && i < 2; i++) {
        initials += names[i].substring(0, 1).toUpperCase();
      }
      return initials;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF06d6a0).withOpacity(0.3), // Assuming all active for now
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF4c6ef5),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                getInitials(employee.fullName),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),

          // Employee Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employee.position,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  employee.department,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),

          // Status and Actions
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF06d6a0).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Active',
                  style: TextStyle(
                    color: Color(0xFF06d6a0),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white60, size: 20),
                    onPressed: () => _showEditEmployeeDialog(employee),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white60, size: 20),
                    onPressed: () => _showEmployeeActions(employee),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(DepartmentStats dept) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: dept.color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(dept.icon, color: dept.color, size: 24),
              Text(
                '${dept.count}',
                style: TextStyle(
                  color: dept.color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dept.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${dept.activeCount} Active',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'No employees found',
            style: TextStyle(color: Colors.white60, fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search or filters',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  List<DepartmentStats> _getDepartmentStats() {
    final List<DepartmentStats> stats = [];
    final colors = [
      const Color(0xFF4c6ef5),
      const Color(0xFF06d6a0),
      const Color(0xFFf72585),
      const Color(0xFFffd60a),
      const Color(0xFF7c3aed),
      const Color(0xFF4cc9f0),
    ];
    final icons = [
      Icons.computer,
      Icons.people,
      Icons.account_balance,
      Icons.campaign,
      Icons.settings,
      Icons.trending_up,
    ];

    for (int i = 1; i < departments.length; i++) {
      final dept = departments[i];
      final deptEmployees = _employees.where((e) => e.department == dept).toList();
      final activeCount = deptEmployees.length; // All are considered active for now

      stats.add(DepartmentStats(
        name: dept,
        count: deptEmployees.length,
        activeCount: activeCount,
        color: colors[(i - 1) % colors.length],
        icon: icons[(i - 1) % icons.length],
      ));
    }

    return stats;
  }

  void _showAddEmployeeDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController employeeIdController = TextEditingController();
    final TextEditingController positionController = TextEditingController();
    String selectedDepartment = 'Information Technology';
    String selectedRole = 'Employee';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF252837),
          title: const Text('Add New Employee', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: employeeIdController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Employee ID',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: positionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Position',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1d29),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedDepartment,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF252837),
                        style: const TextStyle(color: Colors.white),
                        items: departments.skip(1).map((String dept) {
                          return DropdownMenuItem<String>(
                            value: dept,
                            child: Text(dept),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedDepartment = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1d29),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedRole,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF252837),
                        style: const TextStyle(color: Colors.white),
                        items: ['Employee', 'Admin'].map((String role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedRole = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4c6ef5)),
              onPressed: isLoading ? null : () async {
                if (nameController.text.isEmpty ||
                    emailController.text.isEmpty ||
                    employeeIdController.text.isEmpty ||
                    phoneController.text.isEmpty ||
                    positionController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                setDialogState(() {
                  isLoading = true;
                });

                try {
                  final newEmployee = Employee(
                    id: '', // Will be set by Firebase
                    uid: '', // Will be set by Firebase
                    employeeId: employeeIdController.text,
                    fullName: nameController.text,
                    email: emailController.text,
                    phoneNumber: phoneController.text,
                    role: selectedRole,
                    department: selectedDepartment,
                    position: positionController.text,
                    isAdmin: selectedRole == 'Admin',
                    joinDate: DateTime.now(),
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  await _employeeService.createEmployee(newEmployee);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Employee added successfully!'),
                      backgroundColor: Color(0xFF06d6a0),
                    ),
                  );

                  _loadEmployees(); // Reload the list
                } catch (e) {
                  setDialogState(() {
                    isLoading = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add employee: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text('Add Employee', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditEmployeeDialog(Employee employee) {
    final TextEditingController nameController = TextEditingController(text: employee.fullName);
    final TextEditingController phoneController = TextEditingController(text: employee.phoneNumber);
    final TextEditingController positionController = TextEditingController(text: employee.position);
    String selectedDepartment = employee.department;
    String selectedRole = employee.role;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF252837),
          title: Text('Edit ${employee.fullName}', style: const TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: positionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Position',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: const Color(0xFF1a1d29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1d29),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedDepartment,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF252837),
                        style: const TextStyle(color: Colors.white),
                        items: departments.skip(1).map((String dept) {
                          return DropdownMenuItem<String>(
                            value: dept,
                            child: Text(dept),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedDepartment = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1d29),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedRole,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF252837),
                        style: const TextStyle(color: Colors.white),
                        items: ['Employee', 'Admin'].map((String role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedRole = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4c6ef5)),
              onPressed: isLoading ? null : () async {
                setDialogState(() {
                  isLoading = true;
                });

                try {
                  final updatedEmployee = employee.copyWith(
                    fullName: nameController.text,
                    phoneNumber: phoneController.text,
                    position: positionController.text,
                    department: selectedDepartment,
                    role: selectedRole,
                    isAdmin: selectedRole == 'Admin',
                    updatedAt: DateTime.now(),
                  );

                  await _employeeService.updateEmployee(updatedEmployee);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Employee updated successfully!'),
                      backgroundColor: Color(0xFF06d6a0),
                    ),
                  );

                  _loadEmployees(); // Reload the list
                } catch (e) {
                  setDialogState(() {
                    isLoading = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update employee: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text('Update', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmployeeActions(Employee employee) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF252837),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              employee.fullName,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.visibility, color: Color(0xFF4c6ef5)),
              title: const Text('View Details', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showEmployeeDetails(employee);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Color(0xFF06d6a0)),
              title: const Text('Edit Employee', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showEditEmployeeDialog(employee);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history, color: Color(0xFFffd60a)),
              title: const Text('Leave History', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showEmployeeLeaveHistory(employee);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFf72585)),
              title: const Text('Delete Employee', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(employee);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEmployeeDetails(Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252837),
        title: Text(employee.fullName, style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Employee ID', employee.employeeId),
              _buildDetailRow('Email', employee.email),
              _buildDetailRow('Phone', employee.phoneNumber),
              _buildDetailRow('Department', employee.department),
              _buildDetailRow('Position', employee.position),
              _buildDetailRow('Role', employee.role),
              _buildDetailRow('Join Date', employee.joinDate.toString().split(' ')[0]),
              _buildDetailRow('Admin Access', employee.isAdmin ? 'Yes' : 'No'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Color(0xFF4c6ef5))),
          ),
        ],
      ),
    );
  }

  void _showEmployeeLeaveHistory(Employee employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening leave history for ${employee.fullName}...'),
        backgroundColor: const Color(0xFF4c6ef5),
      ),
    );
    // TODO: Navigate to employee-specific leave history screen
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white60, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252837),
        title: const Text('Delete Employee', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete ${employee.fullName}?',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone and will:',
              style: TextStyle(color: Colors.white70),
            ),
            const Text(
              '• Remove employee from all systems',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
            const Text(
              '• Delete their leave history',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
            const Text(
              '• Remove access permissions',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFf72585)),
            onPressed: () async {
              Navigator.pop(context);

              try {
                await _employeeService.deleteEmployee(employee.uid);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${employee.fullName} has been deleted'),
                    backgroundColor: const Color(0xFFf72585),
                  ),
                );
                _loadEmployees(); // Reload the list
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete employee: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF252837),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'More Options',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.file_download, color: Color(0xFF4c6ef5)),
              title: const Text('Export Employee List', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _exportEmployeeList();
              },
            ),
            ListTile(
              leading: const Icon(Icons.analytics, color: Color(0xFF06d6a0)),
              title: const Text('Department Analytics', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showDepartmentAnalytics();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFFffd60a)),
              title: const Text('Employee Settings', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showEmployeeSettings();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _exportEmployeeList() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting employee list... Feature coming soon!'),
        backgroundColor: Color(0xFF4c6ef5),
      ),
    );
    // TODO: Implement CSV/Excel export functionality
  }

  void _showDepartmentAnalytics() {
    final stats = _getDepartmentStats();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252837),
        title: const Text('Department Analytics', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: SingleChildScrollView(
            child: Column(
              children: stats.map((stat) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a1d29),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: stat.color.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(stat.icon, color: stat.color, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat.name,
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '${stat.count} employees (${stat.activeCount} active)',
                            style: const TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${((stat.count / _employees.length) * 100).toStringAsFixed(1)}%',
                      style: TextStyle(color: stat.color, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Color(0xFF4c6ef5))),
          ),
        ],
      ),
    );
  }

  void _showEmployeeSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Employee settings feature coming soon!'),
        backgroundColor: Color(0xFFffd60a),
      ),
    );
    // TODO: Implement employee-wide settings
  }
}

// Department Stats Model
class DepartmentStats {
  final String name;
  final int count;
  final int activeCount;
  final Color color;
  final IconData icon;

  DepartmentStats({
    required this.name,
    required this.count,
    required this.activeCount,
    required this.color,
    required this.icon,
  });
}