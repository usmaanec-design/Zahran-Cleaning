import 'package:flutter/material.dart';

class SupervisorReportsScreen extends StatelessWidget {
  final bool isArabic;

  const SupervisorReportsScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'سپروائزر رپورٹس' : 'Supervisor Reports'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assessment,
              size: 80,
              color: Colors.brown.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic ? 'سپروائزر رپورٹس' : 'Supervisor Reports',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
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
