import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_top_panel.dart';
import '../widgets/dashboard_grid.dart';
import '../services/language_provider.dart';
import 'supervisor_management_screen.dart';
import 'foreman_management_screen.dart';
import 'vehicle_management_screen.dart';
import 'driver_management_screen.dart';
import 'supervisor_attendance_screen.dart';
import 'attendance_management_screen.dart';
import 'complaints_management_screen.dart';
import 'inventory_management_screen.dart';
import 'inventory_screen.dart';
import 'supervisor_reports_screen.dart';
import 'reports/foreman_reports_list_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Admin Password Dialog Function
  void _showAdminPasswordDialog(BuildContext context, bool isArabic) {
    final TextEditingController passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(isArabic ? 'ایڈمن پینل' : 'Admin Panel'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.admin_panel_settings,
                size: 48,
                color: Colors.blue[600],
              ),
              const SizedBox(height: 16),
              Text(
                isArabic
                    ? 'ایڈمن پینل تک رسائی کے لیے پاس ورڈ درج کریں'
                    : 'Enter password to access Admin Panel',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: isArabic
                      ? "پاس ورڈ درج کریں"
                      : "Enter Admin Password",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(isArabic ? 'منسوخ' : 'Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
              ),
              child: Text(isArabic ? 'داخل ہوں' : 'Enter'),
              onPressed: () async {
                final String enteredPassword = passwordController.text;

                // Close popup first
                Navigator.of(context).pop();

                try {
                  // Get admin password from Firestore
                  final doc = await FirebaseFirestore.instance
                      .collection('config')
                      .doc('admin_settings')
                      .get();

                  final String correctPassword =
                      doc.data()?['panelPassword'] ?? 'admin123';

                  // Check if password is correct
                  if (enteredPassword == correctPassword) {
                    // Navigate to Admin Dashboard
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminDashboardScreen(),
                      ),
                    );
                  } else {
                    // Show error message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic ? 'غلط پاس ورڈ!' : 'Incorrect Password!',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  // Fallback to default password if Firestore fails
                  if (enteredPassword == 'admin123') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminDashboardScreen(),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic ? 'غلط پاس ورڈ!' : 'Incorrect Password!',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showFeatureSnackBar(BuildContext context, bool isArabic) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic ? 'یہ فیچر جلد آ رہا ہے!' : 'This feature is coming soon!',
        ),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'ایپ کے بارے میں' : 'About the App'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isArabic
                    ? 'زہران کلیننگ آپریشنز مینیجر'
                    : 'Zahran Cleaning Operations Manager',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isArabic
                    ? 'یہ ایپلیکیشن زہران کمپنی کے مشرقی علاقے (شرق پروجیکٹ) کے آپریشنز کو جدید بنانے، سہل بنانے اور ڈیجیٹائز کرنے کی طرف ایک اہم قدم ہے۔ ہمارا مقصد تمام فیلڈ وسائل کو ایک مرکزی پلیٹ فارم پر لانا ہے تاکہ تیز فیصلہ سازی کو ممکن بنایا جا سکے اور آپریشنل شفافیت کو بہتر بنایا جا سکے۔\n'
                    : 'This application is a significant step towards modernizing, streamlining, and digitizing the operations of Zahran Company\'s Eastern Region (Sharq Project). Our goal is to bring all field resources onto a centralized platform to enable faster decision-making and enhance operational transparency.\n',
              ),
              Text(
                isArabic ? 'مرکزی خصوصیات:' : 'Key Features:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                isArabic
                    ? '• سپروائزر مینجمنٹ: تمام سپروائزرز کو شامل، ترمیم، اور حذف کرنا'
                    : '• Supervisor Management: Add, edit, and delete all supervisors',
              ),
              Text(
                isArabic
                    ? '• فورمین مینجمنٹ: فورمین کو سپروائزرز کو تفویض کرنا'
                    : '• Foreman Management: Assign foremen to supervisors',
              ),
              Text(
                isArabic
                    ? '• گاڑی اور ڈرائیور مینجمنٹ: گاڑیوں اور ڈرائیورز کا مکمل انتظام'
                    : '• Vehicle & Driver Management: Complete management of vehicles and drivers',
              ),
              Text(
                isArabic
                    ? '• انوینٹری مینجمنٹ: کنٹینرز، بیرلز اور دیگر آئٹمز کا ٹریکنگ'
                    : '• Inventory Management: Tracking of containers, barrels, and other items',
              ),
              Text(
                isArabic
                    ? '• حاضری مینجمنٹ: سپروائزرز کی حاضری کا ریکارڈ'
                    : '• Attendance Management: Record supervisor attendance',
              ),
              Text(
                isArabic
                    ? '• شکایات مینجمنٹ: امانہ اور MWMSR شکایات کا انتظام\n'
                    : '• Complaints Management: Manage Amana and MWMSR complaints\n',
              ),
              Text(
                isArabic ? 'ہماری ٹیم:' : 'Our Team:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                isArabic
                    ? '• محمد زہران (پروجیکٹ مینیجر)\n• احمد علی (ٹیکنیکل سپورٹ)\n• سارہ محمد (UI/UX ڈیزائنر)'
                    : '• Muhammad Zahran (Project Manager)\n• Ahmed Ali (Technical Support)\n• Sara Muhammad (UI/UX Designer)',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(isArabic ? 'بند کریں' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'رابطہ کریں' : 'Contact Us'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'زہران کلیننگ کمپنی' : 'Zahran Cleaning Company',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic ? 'فون: +966-11-123-4567' : 'Phone: +966-11-123-4567',
            ),
            Text(
              isArabic
                  ? 'ای میل: info@zahrancleaning.com'
                  : 'Email: info@zahrancleaning.com',
            ),
            Text(
              isArabic
                  ? 'ویب سائٹ: www.zahrancleaning.com'
                  : 'Website: www.zahrancleaning.com',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'بند کریں' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showSignInDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'سائن ان' : 'Sign In'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: isArabic ? 'یوزر نام' : 'Username',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: isArabic ? 'پاس ورڈ' : 'Password',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'منسوخ کریں' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showFeatureSnackBar(context, isArabic);
            },
            child: Text(isArabic ? 'سائن ان' : 'Sign In'),
          ),
        ],
      ),
    );
  }

  void _navigateToSupervisorManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SupervisorManagementScreen()),
    );
  }

  void _navigateToForemanManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForemanManagementScreen()),
    );
  }

  void _navigateToVehicleManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VehicleManagementScreen()),
    );
  }

  void _navigateToDriverManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DriverManagementScreen()),
    );
  }

  void _navigateToSupervisorAttendance(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AttendanceManagementScreen()),
    );
  }

  void _navigateToComplaintsManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ComplaintsManagementScreen()),
    );
  }

  void _navigateToInventoryManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InventoryScreen()),
    );
  }

  void _navigateToForemanReports(BuildContext context, bool isArabic) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForemanReportsListScreen()),
    );
  }

  void _navigateToSupervisorReports(BuildContext context, bool isArabic) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SupervisorReportsScreen(isArabic: isArabic),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isArabic = languageProvider.isArabic;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            CustomTopPanel(
              isArabic: isArabic,
              onLanguageChanged: (newIsArabic) {
                languageProvider.setLanguage(newIsArabic);
              },
              onAbout: () => _showAboutDialog(context, isArabic),
              onContact: () => _showContactDialog(context, isArabic),
              onSignIn: () => _showSignInDialog(context, isArabic),
              onAiChat: () => _showFeatureSnackBar(context, isArabic),
              onAdminPanel: () => _showAdminPasswordDialog(context, isArabic),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: DashboardGrid(
                isArabic: isArabic,
                onSupervisorManagement: () =>
                    _navigateToSupervisorManagement(context),
                onForemanManagement: () =>
                    _navigateToForemanManagement(context),
                onVehicleManagement: () =>
                    _navigateToVehicleManagement(context),
                onDriverManagement: () => _navigateToDriverManagement(context),
                onAttendanceManagement: () =>
                    _navigateToSupervisorAttendance(context),
                onComplaintsManagement: () =>
                    _navigateToComplaintsManagement(context),
                onInventoryManagement: () =>
                    _navigateToInventoryManagement(context),
                onSupervisorReports: () =>
                    _navigateToSupervisorReports(context, isArabic),
                onForemanReports: () =>
                    _navigateToForemanReports(context, isArabic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
