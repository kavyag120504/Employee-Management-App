// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// class EditEmployeeScreen extends StatefulWidget {
//   final String id;
//   final String initialName;
//   final String initialRole;
//
//   const EditEmployeeScreen({
//     super.key,
//     required this.id,
//     required this.initialName,
//     required this.initialRole,
//   });
//
//   @override
//   State<EditEmployeeScreen> createState() => _EditEmployeeScreenState();
// }
//
// class _EditEmployeeScreenState extends State<EditEmployeeScreen> {
//   late TextEditingController nameController;
//   late TextEditingController roleController;
//   bool isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     nameController = TextEditingController(text: widget.initialName);
//     roleController = TextEditingController(text: widget.initialRole);
//   }
//
//   Future<void> updateEmployee() async {
//     setState(() => isLoading = true);
//
//     final uri = Uri.parse('http://192.168.29.75:5000/employees/${widget.id}');
//
//     final response = await http.patch(
//       uri,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         'name': nameController.text.trim(),
//         'role': roleController.text.trim(),
//       }),
//     );
//
//     setState(() => isLoading = false);
//
//     if (response.statusCode == 200) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Employee updated successfully")),
//       );
//       Navigator.pop(context, true); // return true for refresh
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Update failed: ${response.statusCode}")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Edit Employee"),
//         backgroundColor: const Color(0xFF0B0C28),
//       ),
//       backgroundColor: const Color(0xFF0B0C28),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             TextField(
//               controller: nameController,
//               style: const TextStyle(color: Colors.white),
//               decoration: const InputDecoration(
//                 labelText: "Name",
//                 labelStyle: TextStyle(color: Colors.white),
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: roleController,
//               style: const TextStyle(color: Colors.white),
//               decoration: const InputDecoration(
//                 labelText: "Role",
//                 labelStyle: TextStyle(color: Colors.white),
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: isLoading ? null : updateEmployee,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue,
//               ),
//               child: isLoading
//                   ? const CircularProgressIndicator()
//                   : const Text("Update"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class AddEditEmployeeScreen extends StatefulWidget {
  final Map<String, dynamic>? employee;

  const AddEditEmployeeScreen({Key? key, this.employee}) : super(key: key);

  @override
  State<AddEditEmployeeScreen> createState() => _AddEditEmployeeScreenState();
}

class _AddEditEmployeeScreenState extends State<AddEditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String _selectedDepartment = 'IT';
  String _selectedStatus = 'Active';
  DateTime _joiningDate = DateTime.now();

  final List<String> _departments = ['IT', 'HR', 'Marketing', 'Design', 'Finance', 'Operations'];
  final List<String> _statusOptions = ['Active', 'Inactive', 'On Leave'];

  bool get isEditing => widget.employee != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _populateFields();
    }
  }

  void _populateFields() {
    final employee = widget.employee!;
    _nameController.text = employee['name'] ?? '';
    _emailController.text = employee['email'] ?? '';
    _phoneController.text = employee['phone'] ?? '';
    _employeeIdController.text = employee['id'] ?? '';
    _positionController.text = employee['position'] ?? '';
    _selectedDepartment = employee['department'] ?? 'IT';
    _selectedStatus = employee['status'] ?? 'Active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _employeeIdController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _addressController.dispose();
    super.dispose();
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
        title: Text(
          isEditing ? 'Edit Employee' : 'Add Employee',
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section Header
              const Text(
                'Personal Information',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Profile Picture Placeholder
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4c6ef5),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 50),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          // Handle image upload
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFF06d6a0),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Name Field
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Employee ID Field
              _buildTextField(
                controller: _employeeIdController,
                label: 'Employee ID',
                icon: Icons.badge,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter employee ID';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Email Field
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email address';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Phone Field
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              // Work Information Section
              const Text(
                'Work Information',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Position Field
              _buildTextField(
                controller: _positionController,
                label: 'Position/Job Title',
                icon: Icons.work,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter position';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Department Dropdown
              _buildDropdownField(
                label: 'Department',
                icon: Icons.business,
                value: _selectedDepartment,
                items: _departments,
                onChanged: (value) {
                  setState(() {
                    _selectedDepartment = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Status Dropdown
              _buildDropdownField(
                label: 'Status',
                icon: Icons.info,
                value: _selectedStatus,
                items: _statusOptions,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Salary Field
              _buildTextField(
                controller: _salaryController,
                label: 'Salary (Optional)',
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              // Joining Date
              _buildDateField(),

              const SizedBox(height: 20),

              // Address Field
              _buildTextField(
                controller: _addressController,
                label: 'Address (Optional)',
                icon: Icons.location_on,
                maxLines: 3,
              ),

              const SizedBox(height: 40),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveEmployee,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4c6ef5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isEditing ? 'Update Employee' : 'Add Employee',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white60),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252837),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white),
        dropdownColor: const Color(0xFF252837),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white60),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _selectJoiningDate,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF252837),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Colors.white60),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Joining Date',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_joiningDate.day}/${_joiningDate.month}/${_joiningDate.year}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectJoiningDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4c6ef5),
              surface: Color(0xFF252837),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _joiningDate) {
      setState(() {
        _joiningDate = picked;
      });
    }
  }

  void _saveEmployee() {
    if (_formKey.currentState!.validate()) {
      // Create employee data
      final employeeData = {
        'id': _employeeIdController.text,
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'position': _positionController.text,
        'department': _selectedDepartment,
        'status': _selectedStatus,
        'salary': _salaryController.text,
        'address': _addressController.text,
        'joiningDate': _joiningDate.toString(),
        'avatar': _nameController.text.split(' ').map((word) => word[0]).take(2).join().toUpperCase(),
      };

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Employee updated successfully!' : 'Employee added successfully!'),
          backgroundColor: const Color(0xFF06d6a0),
        ),
      );

      // Navigate back
      Navigator.pop(context, employeeData);
    }
  }
}