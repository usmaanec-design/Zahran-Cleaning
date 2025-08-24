import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../auth_service.dart';
import '../l10n/app_localizations.dart';
import '../models/attendance_log.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';

class AttendanceSheetScreen extends StatefulWidget {
  const AttendanceSheetScreen({super.key});

  @override
  State<AttendanceSheetScreen> createState() => _AttendanceSheetScreenState();
}

class _AttendanceSheetScreenState extends State<AttendanceSheetScreen> {
  Supervisor? _currentSupervisor;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentUser();
    });
  }

  Future<void> _loadCurrentUser() async {
    debugPrint('[AttendanceSheet] Loading current user...');
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null || !mounted) {
        debugPrint('[AttendanceSheet] No Firebase user or not mounted');
        setState(() {
          _errorMessage = 'No authenticated user';
          _isLoading = false;
        });
        return;
      }

      final userDoc = await Provider.of<AppDataService>(context, listen: false)
          .getUserDocument(firebaseUser.uid);

      debugPrint('[AttendanceSheet] User doc exists: ${userDoc.exists}');
      
      if (!userDoc.exists) {
        debugPrint('[AttendanceSheet] User document does not exist');
        setState(() {
          _errorMessage = 'Your profile is missing. Contact support.';
          _isLoading = false;
        });
        return;
      }

      final userData = userDoc.data() as Map<String, dynamic>? ?? {};
      debugPrint('[AttendanceSheet] User role: ${userData['role']}');
      debugPrint('[AttendanceSheet] User data: $userData');

      if (userData['role']?.toString().toLowerCase() != 'supervisor') {
        debugPrint('[AttendanceSheet] User is not a supervisor');
        setState(() {
          _errorMessage = 'Only supervisors can access this screen';
          _isLoading = false;
        });
        return;
      }

      // Check for required fields and provide defaults if missing
      final name = userData['name'] ?? 'Supervisor';
      final area = userData['area'] ?? 'default_area';

      if (mounted) {
        setState(() {
          _currentSupervisor = Supervisor(
            id: userDoc.id,
            name_en: name,
            name_ar: name,
            areaId: area,
            email: userData['email'] ?? firebaseUser.email ?? '',
            role: 'supervisor',
          );
          _isLoading = false;
          _errorMessage = null;
        });
        debugPrint('[AttendanceSheet] Supervisor loaded: ${_currentSupervisor?.id}');
      }
    } catch (e) {
      debugPrint('[AttendanceSheet] Error in _loadCurrentUser: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error loading profile: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _launchMap(double lat, double lon) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.mapOpenFailed)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open map: $e')),
        );
      }
    }
  }

  Widget _buildErrorWidget(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 50, color: Colors.red),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.attendanceSheet)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.attendanceSheet)),
        body: _buildErrorWidget(_errorMessage!, _loadCurrentUser),
      );
    }

    if (_currentSupervisor == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.attendanceSheet)),
        body: _buildErrorWidget('No supervisor data available', _loadCurrentUser),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceSheet),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCurrentUser,
          ),
        ],
      ),
      body: StreamBuilder<List<AttendanceLog>>(
        stream: Provider.of<AppDataService>(context).getAttendanceStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorWidget(
              'Error loading attendance data: ${snapshot.error}',
              _loadCurrentUser,
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noAttendanceRecords));
          }

          // Filter logs for current supervisor only
          final myLogs = snapshot.data!
              .where((log) => log.supervisorId == _currentSupervisor!.id)
              .toList();

          if (myLogs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.noAttendanceRecords),
                  const SizedBox(height: 20),
                  Text(
                    'Supervisor ID: ${_currentSupervisor!.id}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Sort by timestamp (newest first)
          myLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return ListView.builder(
            itemCount: myLogs.length,
            itemBuilder: (context, index) {
              final log = myLogs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    DateFormat.yMMMd().add_jm().format(log.timestamp),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Lat: ${log.latitude.toStringAsFixed(4)}, Lon: ${log.longitude.toStringAsFixed(4)}"),
                      InkWell(
                        onTap: () => _launchMap(log.latitude, log.longitude),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(
                            l10n.viewOnMap,
                            style: const TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}