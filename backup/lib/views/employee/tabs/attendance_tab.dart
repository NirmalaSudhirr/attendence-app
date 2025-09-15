import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/attendance_controller.dart';
import '../../../models/attendance_model.dart';
import '../../../models/employee_request_model.dart';

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({Key? key}) : super(key: key);

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab>
    with SingleTickerProviderStateMixin {
  final AttendanceController attendanceController =
      Get.find<AttendanceController>();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        TabBar(
  controller: _tabController,
  labelColor: Colors.brown, // selected tab text color
  indicator: BoxDecoration(
    color: Colors.blueAccent, // Background color for selected tab
    borderRadius: BorderRadius.circular(8), // Rounded corners if needed
  ),
  unselectedLabelColor: Colors.grey, // unselected tab text color
  tabs: const [
    Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text('History'),
        ],
      ),
    ),
    Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.leave_bags_at_home, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text('Apply Leave'),
        ],
      ),
    ),
    Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.request_page, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text('My Requests'),
        ],
      ),
    ),
  ],
),

        
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAttendanceHistory(),
              _buildApplyLeaveForm(),
              _buildMyRequests(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceHistory() {
    return Obx(() {
      final attendanceRecords = attendanceController.getUserAttendance();

      if (attendanceRecords.isEmpty) {
        return const Center(child: Text('No attendance records found'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: attendanceRecords.length,
        itemBuilder: (context, index) {
          final record = attendanceRecords[index];
          final dateFormat = DateFormat('EEE, MMM d, yyyy');
          final timeFormat = DateFormat('h:mm a');

          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateFormat.format(record.checkInTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
                      _buildStatusIndicator(record),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      const Icon(Icons.login, size: 16.0),
                      const SizedBox(width: 8.0),
                      Text(
                        'Check In: ${timeFormat.format(record.checkInTime)}',
                      ),
                    ],
                  ),
                  if (record.checkOutTime != null) ...[
                    const SizedBox(height: 8.0),
                    Row(
                      children: [
                        const Icon(Icons.logout, size: 16.0),
                        const SizedBox(width: 8.0),
                        Text(
                          'Check Out: ${timeFormat.format(record.checkOutTime!)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Row(
                      children: [
                        const Icon(Icons.timer, size: 16.0),
                        const SizedBox(width: 8.0),
                        Text('Duration: ${record.formattedDuration}'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildStatusIndicator(AttendanceModel record) {
    if (record.checkOutTime == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: const Text('Active', style: TextStyle(color: Colors.white)),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: const Text('Completed', style: TextStyle(color: Colors.white)),
      );
    }
  }

  Widget _buildApplyLeaveForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type dropdown
            DropdownButtonFormField<String>(
              value:
                  attendanceController.typeController.text.isEmpty
                      ? null
                      : attendanceController.typeController.text,
              decoration: const InputDecoration(
                labelText: 'Request Type',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'leave', child: Text('Leave')),
                DropdownMenuItem(
                  value: 'permission',
                  child: Text('Permission'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  attendanceController.typeController.text = value;
                }
              },
            ),
            const SizedBox(height: 16.0),

            // Date picker
            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(
                    text: DateFormat(
                      'EEE, MMM d, yyyy',
                    ).format(attendanceController.dateController.value),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // Reason
            TextField(
              controller: attendanceController.reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24.0),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton(
                onPressed:
                    attendanceController.isLoading.value
                        ? null
                        : () => attendanceController.applyRequest(),
                child:
                    attendanceController.isLoading.value
                        ? const CircularProgressIndicator()
                        : const Text('Submit Request'),
              ),
            ),
            const SizedBox(height: 16.0),

            // Error message
            if (attendanceController.errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.red.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        attendanceController.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),

            // Success message
            if (attendanceController.successMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.green.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        attendanceController.successMessage.value,
                        style: const TextStyle(color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildMyRequests() {
    return Obx(() {
      final requests = attendanceController.getUserRequests();

      if (requests.isEmpty) {
        return const Center(child: Text('No requests found'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          final dateFormat = DateFormat('EEE, MMM d, yyyy');

          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        request.type[0].toUpperCase() +
                            request.type.substring(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
                      _buildRequestStatusIndicator(request),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16.0),
                      const SizedBox(width: 8.0),
                      Text('Date: ${dateFormat.format(request.date)}'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.notes, size: 16.0),
                      const SizedBox(width: 8.0),
                      Expanded(child: Text('Reason: ${request.reason}')),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildRequestStatusIndicator(EmployeeRequestModel request) {
    Color color;
    switch (request.status) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: Text(
        request.status[0].toUpperCase() + request.status.substring(1),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: attendanceController.dateController.value,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != attendanceController.dateController.value) {
      attendanceController.dateController.value = picked;
    }
  }
}
