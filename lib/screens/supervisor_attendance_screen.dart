import 'package:flutter/material.dart';

class SupervisorAttendanceScreen extends StatelessWidget {
  final bool isArabic;

  const SupervisorAttendanceScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'حاضری مینجمنٹ' : 'Attendance Management'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.how_to_reg,
              size: 80,
              color: Colors.teal.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic ? 'حاضری مینجمنٹ' : 'Attendance Management',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isArabic
                  ? 'یہ فیچر جلد آ رہا ہے!'
                  : 'This feature is coming soon!',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isArabic ? 'واپس جائیں' : 'Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
