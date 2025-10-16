//
// import 'package:flutter/material.dart';
//
// class EmployeeListScreen extends StatefulWidget {
//   const EmployeeListScreen({Key? key}) : super(key: key);
//
//   @override
//   State<EmployeeListScreen> createState() => _EmployeeListScreenState();
// }
//
// class _EmployeeListScreenState extends State<EmployeeListScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedDepartment = 'All';
//
//   final List<Map<String, dynamic>> _employees = [
//     {
//       'id': '001',
//       'name': 'John Doe',
//       'position': 'Software Engineer',
//       'department': 'IT',
//       'email': 'john.doe@company.com',
//       'phone': '+1 234 567 8901',
//       'status': 'Active',
//       'avatar': 'JD',
//     },
//     {
//       'id': '002',
//       'name': 'Sarah Smith',
//       'position': 'HR Manager',
//       'department': 'HR',
//       'email': 'sarah.smith@company.com',
//       'phone': '+1 234 567 8902',
//       'status': 'Active',
//       'avatar': 'SS',
//     },
//     {
//       'id': '003',
//       'name': 'Mike Johnson',
//       'position': 'Marketing Lead',
//       'department': 'Marketing',
//       'email': 'mike.johnson@company.com',
//       'phone': '+1 234 567 8903',
//       'status': 'On Leave',
//       'avatar': 'MJ',
//     },
//     {
//       'id': '004',
//       'name': 'Emily Davis',
//       'position': 'UI Designer',
//       'department': 'Design',
//       'email': 'emily.davis@company.com',
//       'phone': '+1 234 567 8904',
//       'status': 'Active',
//       'avatar': 'ED',
//     },
//   ];
//
//   List<Map<String, dynamic>> get filteredEmployees {
//     return _employees.where((employee) {
//       final matchesSearch = employee['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
//           employee['position'].toLowerCase().contains(_searchQuery.toLowerCase());
//       final matchesDepartment = _selectedDepartment == 'All' || employee['department'] == _selectedDepartment;
//       return matchesSearch && matchesDepartment;
//     }).toList();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF1a1d29),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF1a1d29),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           'Employees',
//           style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.filter_list, color: Colors.white),
//             onPressed: _showFilterDialog,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Search and Stats Header
//           Container(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 // Search Bar
//                 Container(
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF252837),
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   child: TextField(
//                     controller: _searchController,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: const InputDecoration(
//                       hintText: 'Search employees...',
//                       hintStyle: TextStyle(color: Colors.white60),
//                       prefixIcon: Icon(Icons.search, color: Colors.white60),
//                       border: InputBorder.none,
//                       contentPadding: EdgeInsets.all(20),
//                     ),
//                     onChanged: (value) {
//                       setState(() {
//                         _searchQuery = value;
//                       });
//                     },
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Quick Stats
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildQuickStat('Total', _employees.length.toString(), const Color(0xFF4c6ef5)),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: _buildQuickStat('Active', _employees.where((e) => e['status'] == 'Active').length.toString(), const Color(0xFF06d6a0)),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: _buildQuickStat('On Leave', _employees.where((e) => e['status'] == 'On Leave').length.toString(), const Color(0xFFf72585)),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//
//           // Employee List
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: filteredEmployees.length,
//               itemBuilder: (context, index) {
//                 final employee = filteredEmployees[index];
//                 return _buildEmployeeCard(employee);
//               },
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: const Color(0xFF4c6ef5),
//         onPressed: () {
//           // Navigate to add employee screen
//           Navigator.pushNamed(context, '/add-employee');
//         },
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
//
//   Widget _buildQuickStat(String label, String value, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
//       decoration: BoxDecoration(
//         color: const Color(0xFF252837),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         children: [
//           Text(
//             value,
//             style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             label,
//             style: const TextStyle(color: Colors.white70, fontSize: 12),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmployeeCard(Map<String, dynamic> employee) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 15),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: const Color(0xFF252837),
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               // Avatar
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF4c6ef5),
//                   borderRadius: BorderRadius.circular(25),
//                 ),
//                 child: Center(
//                   child: Text(
//                     employee['avatar'],
//                     style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(width: 15),
//
//               // Employee Info
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       employee['name'],
//                       style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       employee['position'],
//                       style: const TextStyle(color: Colors.white70, fontSize: 14),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       employee['department'],
//                       style: const TextStyle(color: Colors.white60, fontSize: 12),
//                     ),
//                   ],
//                 ),
//               ),
//
//               // Status Badge
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                 decoration: BoxDecoration(
//                   color: employee['status'] == 'Active'
//                       ? const Color(0xFF06d6a0).withOpacity(0.2)
//                       : const Color(0xFFf72585).withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Text(
//                   employee['status'],
//                   style: TextStyle(
//                     color: employee['status'] == 'Active'
//                         ? const Color(0xFF06d6a0)
//                         : const Color(0xFFf72585),
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 15),
//
//           // Contact Info
//           Row(
//             children: [
//               Icon(Icons.email, color: Colors.white60, size: 16),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   employee['email'],
//                   style: const TextStyle(color: Colors.white60, fontSize: 12),
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 8),
//
//           Row(
//             children: [
//               Icon(Icons.phone, color: Colors.white60, size: 16),
//               const SizedBox(width: 8),
//               Text(
//                 employee['phone'],
//                 style: const TextStyle(color: Colors.white60, fontSize: 12),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 15),
//
//           // Action Buttons
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/edit-employee', arguments: employee);
//                   },
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4c6ef5),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 10),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/employee-details', arguments: employee);
//                   },
//                   icon: const Icon(Icons.visibility, size: 16),
//                   label: const Text('View'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF06d6a0),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 10),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showFilterDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: const Color(0xFF252837),
//           title: const Text('Filter by Department', style: TextStyle(color: Colors.white)),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               'All', 'IT', 'HR', 'Marketing', 'Design'
//             ].map((department) {
//               return RadioListTile<String>(
//                 title: Text(department, style: const TextStyle(color: Colors.white)),
//                 value: department,
//                 groupValue: _selectedDepartment,
//                 activeColor: const Color(0xFF4c6ef5),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedDepartment = value!;
//                   });
//                   Navigator.pop(context);
//                 },
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
// }
