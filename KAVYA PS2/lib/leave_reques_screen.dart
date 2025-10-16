import 'package:flutter/material.dart';
import 'package:login_page/services/api_service.dart';

class LeaveRequestScreen extends StatefulWidget {
  final String name;
  const LeaveRequestScreen({super.key, required this.name});


  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  DateTime? fromDate;
  DateTime? toDate;
  final TextEditingController reasonController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C28),
      appBar: AppBar(
        title: const Text('Leave Request'),
        backgroundColor: const Color(0xFF0B0C28),
        elevation: 0,
      ),
      body: Center(
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Leave Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Name Field
          Text(
            "Name: ${widget.name}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
              const SizedBox(height: 20),

              // Date Pickers Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("From Date",
                            style:
                            TextStyle(fontWeight: FontWeight.w500, color: Colors.black)),
                        GestureDetector(
                          onTap: () => _selectDate(
                              context: context, isFromDate: true),
                          child: AbsorbPointer(
                            child: TextFormField(
                              style: TextStyle(color: Colors.black),
                              decoration: InputDecoration(
                                hintText: fromDate == null
                                    ? 'Select start date'
                                    : fromDate!
                                    .toLocal()
                                    .toString()
                                    .split(' ')[0],
                                border: const OutlineInputBorder(),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("To Date",
                            style:
                            TextStyle(fontWeight: FontWeight.w500,color: Colors.black)),
                        GestureDetector(
                          onTap: () => _selectDate(
                              context: context, isFromDate: false),
                          child: AbsorbPointer(
                            child: TextFormField(
                              style: TextStyle(color: Colors.black),
                              decoration: InputDecoration(
                                hintText: toDate == null
                                    ? 'Select end date'
                                    : toDate!
                                    .toLocal()
                                    .toString()
                                    .split(' ')[0],
                                border: const OutlineInputBorder(),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Reason Field
              const Text("Reason",
                  style: TextStyle(fontWeight: FontWeight.w500,color: Colors.black)),
              TextFormField(
                controller: reasonController,
                style: TextStyle(color: Colors.black),
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter reason for leave',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    final name = 'Kavya'; // or pass this dynamically
                    final from = fromDate?.toIso8601String().split('T')[0];
                    final to = toDate?.toIso8601String().split('T')[0];
                    final reason = reasonController.text.trim();

                    if (from == null || to == null || reason.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("All fields are required")),
                      );
                      return;
                    }

                    final success = await ApiService.submitLeave(
                      name: name,
                      fromDate: from,
                      toDate: to,
                      reason: reason,
                    );

                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Leave submitted successfully")),
                      );
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Failed to submit leave")),
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Submit Request',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Date Picker Function
  Future<void> _selectDate({
    required BuildContext context,
    required bool isFromDate,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }
}
