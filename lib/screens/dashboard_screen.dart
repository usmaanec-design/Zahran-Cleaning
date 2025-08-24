import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zahrancleaning/models/task_record.dart';
import 'package:zahrancleaning/models/supervisor.dart';
import 'package:zahrancleaning/screens/admin/ultimate_supervisor_report_screen.dart';
import 'package:zahrancleaning/screens/login_screen.dart';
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
import '../services/user_provider.dart';
import 'supervisor/task_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

 void _showAdminPasswordDialog(BuildContext context, bool isArabic) async {
  // Debug print to confirm function is called
  debugPrint('Admin password dialog opened');
  
  final passwordController = TextEditingController();
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  // 1. First try to get password from Firestore
  String correctPassword = 'admin123'; // Default fallback
  try {
    debugPrint('Attempting to fetch password from Firestore...');
    
    final doc = await FirebaseFirestore.instance
        .collection('config')
        .doc('admin_settings')
        .get()
        .timeout(const Duration(seconds: 5));

    if (doc.exists) {
      final dynamic passwordData = doc.data()?['panelPassword'];
      debugPrint('Raw password data from Firestore: $passwordData');
      
      // Handle different possible data types
      if (passwordData != null) {
        correctPassword = passwordData.toString().trim();
        debugPrint('Trimmed password from Firestore: "$correctPassword"');
      } else {
        debugPrint('panelPassword field is null, using default');
      }
    } else {
      debugPrint('admin_settings document does not exist, using default');
    }
  } catch (e) {
    debugPrint('Error fetching password: $e');
  }

  debugPrint('Final password to compare against: "$correctPassword"');

  // 2. Show the password dialog
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isArabic ? 'لوحة تحكم المسؤول' : 'Admin Panel'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.admin_panel_settings, size: 48, color: Colors.blue[600]),
          const SizedBox(height: 16),
          Text(
            isArabic 
                ? 'أدخل كلمة المرور للوصول إلى لوحة المسؤول'
                : 'Enter password to access Admin Panel',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: isArabic ? 'أدخل كلمة المرور' : 'Enter Admin Password',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.lock),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
          child: Text(isArabic ? 'دخول' : 'Enter'),
          onPressed: () {
            final enteredPassword = passwordController.text.trim();
            debugPrint('User entered: "$enteredPassword"');
            
            Navigator.of(context).pop();
            
            if (enteredPassword == correctPassword) {
              debugPrint('Password correct! Navigating to admin dashboard');
              navigator.push(
                MaterialPageRoute(
                  builder: (context) => const AdminDashboardScreen(),
                ),
              );
            } else {
              debugPrint('Password incorrect. Expected: "$correctPassword"');
              scaffoldMessenger.showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic ? 'كلمة المرور غير صحيحة!' : 'Incorrect Password!',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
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
                    ? 'تم تطوير هذا التطبيق بواسطة محمد عثمان. تم إنشاء هذا التطبيق لمشروع "ظِهران الشرق" لتسجيل المهام اليومية وجعلها سهلة المتابعة. يساعد التطبيق على إدارة إجمالي العناصر في المخزون، الأعمال اليومية، والمعلومات الهامة الأخرى بكفاءة.  في المستقبل، نهدف إلى تحسين هذا التطبيق أكثر، بما في ذلك:  تسجيل بيانات المركبات، كمية الوقود المستخدمة، والمسافة المقطوعة.  إعداد تقارير فورية عن حوادث المركبات.  متابعة تقدم عمل المشرفين في كل منطقة.  تصنيف المشرفين بناءً على أداء عملهم.  يهدف هذا التطبيق إلى جعل العمل أكثر فعالية وشفافية وسهولة لكل من الإدارة والموظفين.۔\n'
                    : 'This application is developed by Muhammad Usman.This app has been created for the "Zahran Sharq Project" to record daily tasks and make them easy to track. It helps manage total inventory items, daily work, and other important information efficiently.In the future, we aim to further improve this app, including:Keeping records of vehicles, their diesel usage, and distance traveled.Generating instant reports of vehicle accidents.Tracking the progress of supervisors in each area.Ranking supervisors based on their work performance.The purpose of this app is to make work more effective, transparent, and easier for both management and staff.\n',
              ),
              Text(
                isArabic ? 'الميزات الرئيسية:' : 'Key Features:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                isArabic
                    ? '• إدارة المشرفين: إضافة وتحرير وحذف جميع المشرفين'
                    : '• Supervisor Management: Add, edit, and delete all supervisors',
              ),
              Text(
                isArabic
                    ? '• إدارة العمال: تعيين رؤساء العمال للمشرفين'
                    : '• Foreman Management: Assign foremen to supervisors',
              ),
              Text(
                isArabic
                    ? '• إدارة المركبات والسائقين: إدارة كاملة للمركبات والسائقين'
                    : '• Vehicle & Driver Management: Complete management of vehicles and drivers',
              ),
              Text(
                isArabic
                    ? '• إدارة المخزون: تتبع الحاويات والبراميل والعناصر الأخرى'
                    : '• Inventory Management: Tracking of containers, barrels, and other items',
              ),
              Text(
                isArabic
                    ? '• إدارة الحضور: تسجيل حضور المشرف'
                    : '• Attendance Management: Record supervisor attendance',
              ),
              Text(
                isArabic
                    ? '• إدارة الشكاوى: إدارة شكاوى أمانة وMWMSR\n'
                    : '• Complaints Management: Manage Amana and MWMSR complaints\n',
              ),
             
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(isArabic ? ' يغلق' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'اتصل بنا ' : 'Contact Us'),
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
              isArabic ? 'فون: 966503763410' : 'phone number     +966503763410',
            ),
            Text(
              isArabic
                  ? 'بريد إلكتروني : usmaan.ec@gmail.com'
                  : 'Email: usmaan.ec@gmail.com',
            ),
            GestureDetector(
  onTap: () async {
    final url = Uri.parse('https://www.linkedin.com/in/0s3an');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  },
  child: Text(
    isArabic
        ? 'ملف لينكدإن الشخصي : https://www.linkedin.com/in/0s3an'
        : 'LINKEDIN PROFILE: https://www.linkedin.com/in/0s3an',
    style: TextStyle(
      color: Colors.blue, // Optional: make it look like a link
      decoration: TextDecoration.underline, // Optional: underline
    ),
  ),
),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? ' يغلق' : 'Close'),
          ),
        ],
      ),
    );
  }

void _signOut(BuildContext context, bool isArabic) async {
  try {
    // Sign out the user
    await FirebaseAuth.instance.signOut();

    // Immediately navigate to LoginScreen, removing all previous routes
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false, // Removes all previous routes
    );
  } catch (e) {
    // If an error occurs, show a SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? '    خطأ في تسجيل الخروج! ' : 'Error signing out!'),
        backgroundColor: Colors.red,
      ),
    );
  }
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

void _navigateToSupervisorReports(BuildContext context, bool isArabic) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return; // no user logged in

  try {
    final doc = await FirebaseFirestore.instance
        .collection('supervisors')
        .doc(user.uid) // assumes you use uid as docId
        .get();

    if (doc.exists && doc.data() != null) {
      final supervisor = Supervisor.fromJson(doc.data()!, doc.id);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UltimateSupervisorReportScreen(
            
            supervisor: supervisor,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supervisor record not found in Firestore')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error fetching supervisor: $e')),
    );
  }
}



  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isArabic = languageProvider.isArabic;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final isSupervisor = (userProvider.userRole ?? '').toLowerCase() == 'supervisor';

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
              onSignOut: () => _signOut(context, isArabic),
             
              onAdminPanel: () => _showAdminPasswordDialog(context, isArabic),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: DashboardGrid(
                isArabic: isArabic,
                // onSupervisorManagement: () =>
                //     _navigateToSupervisorManagement(context),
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
      floatingActionButton: isSupervisor
          ? Builder(
              builder: (context) {
                // Determine supervisor IDs (Auth UID and optional profile ID)
                final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                final userProvider = Provider.of<UserProvider>(context, listen: false);
                final profileId = userProvider.userId ?? '';
                final supIds = {uid, profileId}.where((e) => e.isNotEmpty).toList();

                if (supIds.isEmpty) {
                  return _fab(context, isArabic, pendingCount: 0);
                }

                final pendingStr = taskStatusToString(TaskStatus.pending);
                final q = FirebaseFirestore.instance
                    .collection('tasks')
                    .where('supervisorId', whereIn: supIds)
                    .where('status', isEqualTo: pendingStr);

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: q.snapshots(),
                  builder: (context, snap) {
                    final count = snap.hasData ? (snap.data!.docs.length) : 0;
                    return _fab(context, isArabic, pendingCount: count);
                  },
                );
              },
            )
          : null,
    );
  }
}

Widget _fab(BuildContext context, bool isArabic, {required int pendingCount}) {
  return FloatingActionButton.extended(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SupervisorTaskListScreen()),
      );
    },
    icon: Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.task_alt),
        if (pendingCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                pendingCount > 99 ? '99+' : '$pendingCount',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    ),
    label: Text(isArabic ? 'مهامي' : 'My Tasks'),
  );
}
