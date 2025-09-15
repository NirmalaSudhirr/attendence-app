import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/employee_controller.dart';
import '../../../controllers/attendance_controller.dart';
import '../../../models/employee_request_model.dart';

class EmployeeManagementTab extends StatefulWidget {
  const EmployeeManagementTab({Key? key}) : super(key: key);

  @override
  State<EmployeeManagementTab> createState() => _EmployeeManagementTabState();
}

class _EmployeeManagementTabState extends State<EmployeeManagementTab>
    with SingleTickerProviderStateMixin {
  final EmployeeController employeeController = Get.find<EmployeeController>();
  final AttendanceController attendanceController =
      Get.find<AttendanceController>();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
  labelColor: Colors.brown, // Selected tab text color
  unselectedLabelColor: Colors.amber, // Unselected tab text color
  
  indicator: BoxDecoration(
    color: Colors.blue, // Background color for selected tab
    borderRadius: BorderRadius.circular(8), // Rounded corners if needed
  ),
  tabs: const [
    Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_add, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text('Add Employee'),
        ],
      ),
    ),
    Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list_alt, color: Colors.red),
          SizedBox(width: 8),
          Text('Manage Requests'),
        ],
      ),
    ),
  ],
),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_buildAddEmployeeForm(), _buildManageRequests()],
          ),
        ),
      ],
    );
  }

  Widget _buildAddEmployeeForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: employeeController.nameController,
              decoration: const InputDecoration(
                labelText: 'Employee Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: employeeController.emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: employeeController.passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24.0),
            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton(
                onPressed:
                    employeeController.isLoading.value
                        ? null
                        : () => employeeController.createEmployee(),
                child:
                    employeeController.isLoading.value
                        ? const CircularProgressIndicator()
                        : const Text('Create Employee'),
              ),
            ),
            const SizedBox(height: 16.0),
            if (employeeController.errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.red.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        employeeController.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            if (employeeController.successMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.green.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        employeeController.successMessage.value,
                        style: const TextStyle(color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24.0),
            const Text(
              'Employees',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildEmployeeList(),
          ],
        );
      }),
    );
  }

  Widget _buildEmployeeList() {
    final employees = employeeController.getEmployeesForCurrentOrg();

    if (employees.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No employees found'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: employees.length,
      itemBuilder: (context, index) {
        final employee = employees[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(employee.name),
            subtitle: Text(employee.email),
            trailing: const Icon(Icons.more_vert),
          ),
        );
      },
    );
  }

  Widget _buildManageRequests() {
    return Obx(() {
      final requests = attendanceController.getOrgRequests();

      if (requests.isEmpty) {
        return const Center(child: Text('No pending requests'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return _buildRequestCard(request);
        },
      );
    });
  }

  Widget _buildRequestCard(EmployeeRequestModel request) {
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.employeeName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    ),
                    Text(
                      '${request.type[0].toUpperCase()}${request.type.substring(1)} Request',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                _buildStatusBadge(request.status),
              ],
            ),
            const Divider(),
            Text('Reason: ${request.reason}'),
            Text(
              'Date: ${request.date.day}/${request.date.month}/${request.date.year}',
            ),
            const SizedBox(height: 16.0),
            if (request.status == 'pending')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed:
                        () =>
                            _updateRequestStatus(request.requestId, 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8.0),
                  ElevatedButton(
                    onPressed:
                        () =>
                            _updateRequestStatus(request.requestId, 'approved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Approve'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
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
        status[0].toUpperCase() + status.substring(1),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  void _updateRequestStatus(String requestId, String status) async {
    final success = await attendanceController.updateRequestStatus(
      requestId,
      status,
    );

    if (success) {
      Get.snackbar(
        'Success',
        'Request updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        attendanceController.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
