import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AttendanceRecordsScreen extends StatefulWidget {
  const AttendanceRecordsScreen({Key? key}) : super(key: key);

  @override
  _AttendanceRecordsScreenState createState() => _AttendanceRecordsScreenState();
}

class _AttendanceRecordsScreenState extends State<AttendanceRecordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _searchDate;
  String? _searchStatus; // New variable to filter by status

  // Sample attendance data (you can replace this with real data from your database)
  final List<Map<String, String>> attendanceData = [
    {"date": "2024-11-01", "time": "09:00 AM", "status": "Present"},
    {"date": "2024-11-02", "time": "09:00 AM", "status": "Absent"},
    {"date": "2024-11-03", "time": "09:00 AM", "status": "Present"},
  ];

  // Method to pick a date from the calendar
  Future<void> _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _searchDate = DateFormat('yyyy-MM-dd').format(pickedDate);
        _searchController.text = _searchDate!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate totals
    int totalClasses = attendanceData.length;
    int totalPresent = attendanceData.where((record) => record['status'] == 'Present').length;
    int totalAbsent = attendanceData.where((record) => record['status'] == 'Absent').length;

    // Filtered attendance data based on search date and status
    final filteredData = attendanceData.where((record) {
      final matchesDate = _searchDate == null || record['date'] == _searchDate;
      final matchesStatus = _searchStatus == null || record['status'] == _searchStatus;
      return matchesDate && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Records"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Row of 3 buttons for total classes, total present, and total absent
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatButton("Classes", totalClasses.toString(), () {
                  setState(() {
                    _searchStatus = null; // Show all records
                  });
                }),
                _buildStatButton("Present", totalPresent.toString(), () {
                  setState(() {
                    _searchStatus = "Present"; // Filter by Present status
                  });
                }),
                _buildStatButton("Absent", totalAbsent.toString(), () {
                  setState(() {
                    _searchStatus = "Absent"; // Filter by Absent status
                  });
                }),
              ],
            ),
            const SizedBox(height: 20),
            // Search by date input field and calendar button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    readOnly: true, // Prevent manual input
                    decoration: const InputDecoration(
                      labelText: "Select date",
                      border: OutlineInputBorder(),
                    ),
                    onTap: () => _pickDate(context), // Open date picker on tap
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _searchDate = _searchController.text;
                    });
                  },
                  child: const Text("Search"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _searchDate = null;
                      _searchStatus = null; // Clear status filter
                      _searchController.clear();
                    });
                  },
                  child: const Text("All"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // List of attendance records
            Expanded(
              child: filteredData.isEmpty
                  ? const Center(child: Text("No records found."))
                  : ListView.builder(
                itemCount: filteredData.length,
                itemBuilder: (context, index) {
                  final record = filteredData[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      title: Text("Date: ${record['date']}"),
                      subtitle: Text("Time: ${record['time']}"),
                      trailing: Text(
                        record['status']!,
                        style: TextStyle(
                          color: record['status'] == 'Present' ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a button for the statistics with a tap callback
  Widget _buildStatButton(String label, String value, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.black)),
          Text(value, style: const TextStyle(fontSize: 18, color: Colors.black)),
        ],
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
        backgroundColor: Colors.white54, // Change button color to gray
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // Reduce the curve (lower value for less rounding)
        ),
      ),
    );
  }
}
