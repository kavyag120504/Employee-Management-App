import 'package:flutter/material.dart';

class DepartmentManagerScreen extends StatefulWidget {
  const DepartmentManagerScreen({super.key});

  @override
  State<DepartmentManagerScreen> createState() => _DepartmentManagerScreenState();
}

class _DepartmentManagerScreenState extends State<DepartmentManagerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedDepartmentFilter = 'All';

  // Sample employee data
  List<Employee> employees = [
    Employee(1, 'John Doe', 'john.doe@company.com', 'Software Engineer', 'Information Technology'),
    Employee(2, 'Sarah Smith', 'sarah.smith@company.com', 'HR Manager', 'Human Resources'),
    Employee(3, 'Mike Johnson', 'mike.johnson@company.com', 'Operations Lead', 'Operations'),
    Employee(4, 'Emily Davis', 'emily.davis@company.com', 'Financial Analyst', 'Finance'),
    Employee(5, 'Alex Brown', 'alex.brown@company.com', 'Sales Representative', 'Sales'),
    Employee(6, 'Lisa Wilson', 'lisa.wilson@company.com', 'Marketing Specialist', 'Marketing'),
    Employee(7, 'David Miller', 'david.miller@company.com', 'IT Support', 'Information Technology'),
    Employee(8, 'Anna Garcia', 'anna.garcia@company.com', 'Recruiter', 'Human Resources'),
    Employee(9, 'Tom Anderson', 'tom.anderson@company.com', 'Operations Manager', 'Operations'),
    Employee(10, 'Jessica Taylor', 'jessica.taylor@company.com', 'Accountant', 'Finance'),
  ];

  final List<String> departments = [
    'Information Technology',
    'Human Resources',
    'Operations',
    'Finance',
    'Sales',
    'Marketing',
  ];

  final List<String> filterOptions = [
    'All',
    'Information Technology',
    'Human Resources',
    'Operations',
    'Finance',
    'Sales',
    'Marketing',
  ];

  List<Employee> get filteredEmployees {
    List<Employee> filtered = employees;

    // Filter by department
    if (_selectedDepartmentFilter != 'All') {
      filtered = filtered.where((emp) => emp.department == _selectedDepartmentFilter).toList();
    }

    // Filter by search
    if (_searchController.text.isNotEmpty) {
      filtered = filtered.where((emp) =>
      emp.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          emp.email.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          emp.position.toLowerCase().contains(_searchController.text.toLowerCase())
      ).toList();
    }

    return filtered;
  }

  Color getDepartmentColor(String department) {
    switch (department) {
      case 'Information Technology':
        return const Color(0xFF4c6ef5);
      case 'Human Resources':
        return const Color(0xFF06d6a0);
      case 'Operations':
        return const Color(0xFF7c3aed);
      case 'Finance':
        return const Color(0xFFffd60a);
      case 'Sales':
        return const Color(0xFFf72585);
      case 'Marketing':
        return const Color(0xFF4cc9f0);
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
          'Department Manager',
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                _searchController.clear();
                _selectedDepartmentFilter = 'All';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Filters cleared'),
                  backgroundColor: Color(0xFF4c6ef5),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Stats
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4c6ef5), Color(0xFF7c3aed)],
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
                        'Total Employees',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        '${employees.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Departments',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        '${departments.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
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
                  child: const Icon(Icons.business, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),

          // Search and Filter Section
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252837),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF4c6ef5).withValues(alpha: 0.3)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search employees...',
                      hintStyle: TextStyle(color: Colors.white60),
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Color(0xFF4c6ef5)),
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                ),

                const SizedBox(height: 15),

                // Department Filter
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252837),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF06d6a0).withValues(alpha: 0.3)),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedDepartmentFilter,
                    dropdownColor: const Color(0xFF252837),
                    underline: const SizedBox(),
                    icon: const Icon(Icons.filter_list, color: Color(0xFF06d6a0)),
                    isExpanded: true,
                    style: const TextStyle(color: Colors.white),
                    items: filterOptions.map((String dept) {
                      return DropdownMenuItem<String>(
                        value: dept,
                        child: Text(
                          dept == 'All' ? 'All Departments' : dept,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedDepartmentFilter = newValue!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Results Count
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Showing ${filteredEmployees.length} employees',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Spacer(),
                if (_selectedDepartmentFilter != 'All')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: getDepartmentColor(_selectedDepartmentFilter).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: getDepartmentColor(_selectedDepartmentFilter).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      _selectedDepartmentFilter,
                      style: TextStyle(
                        color: getDepartmentColor(_selectedDepartmentFilter),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Employee List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredEmployees.length,
              itemBuilder: (context, index) {
                final employee = filteredEmployees[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252837),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: getDepartmentColor(employee.department).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: getDepartmentColor(employee.department).withValues(alpha: 0.2),
                            child: Text(
                              employee.name.split(' ').map((e) => e[0]).join(''),
                              style: TextStyle(
                                color: getDepartmentColor(employee.department),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  employee.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  employee.position,
                                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                                Text(
                                  employee.email,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showDepartmentChangeDialog(employee),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: getDepartmentColor(employee.department).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: getDepartmentColor(employee.department).withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    employee.department,
                                    style: TextStyle(
                                      color: getDepartmentColor(employee.department),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.edit,
                                    size: 14,
                                    color: getDepartmentColor(employee.department),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDepartmentChangeDialog(Employee employee) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF252837),
          title: Text(
            'Change Department',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Employee: ${employee.name}',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                'Current: ${employee.department}',
                style: TextStyle(
                  color: getDepartmentColor(employee.department),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select new department:',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...departments.map((dept) =>
                  GestureDetector(
                    onTap: () {
                      if (dept != employee.department) {
                        _changeDepartment(employee, dept);
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dept == employee.department
                            ? getDepartmentColor(dept).withValues(alpha: 0.3)
                            : const Color(0xFF1a1d29),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: getDepartmentColor(dept).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: getDepartmentColor(dept),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              dept,
                              style: TextStyle(
                                color: dept == employee.department
                                    ? getDepartmentColor(dept)
                                    : Colors.white,
                                fontWeight: dept == employee.department
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (dept == employee.department)
                            Icon(
                              Icons.check_circle,
                              color: getDepartmentColor(dept),
                              size: 18,
                            ),
                        ],
                      ),
                    ),
                  ),
              ).toList(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        );
      },
    );
  }

  void _changeDepartment(Employee employee, String newDepartment) {
    setState(() {
      final index = employees.indexWhere((emp) => emp.id == employee.id);
      if (index != -1) {
        employees[index].department = newDepartment;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${employee.name} moved to $newDepartment'),
        backgroundColor: getDepartmentColor(newDepartment),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            // Implement undo functionality if needed
          },
        ),
      ),
    );
  }
}

class Employee {
  final int id;
  final String name;
  final String email;
  final String position;
  String department;

  Employee(this.id, this.name, this.email, this.position, this.department);
}