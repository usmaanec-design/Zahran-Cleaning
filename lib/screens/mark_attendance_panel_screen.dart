import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/services/location_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../services/app_data_service.dart';

class MarkAttendancePanelScreen extends StatefulWidget {
  const MarkAttendancePanelScreen({super.key});

  @override
  State<MarkAttendancePanelScreen> createState() => _MarkAttendancePanelScreenState();
}

class _MarkAttendancePanelScreenState extends State<MarkAttendancePanelScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _markAttendance() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get Firebase UID of current supervisor
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw Exception("Supervisor not logged in");
      }

      // Get current location via platform-conditional service
      final ll = await LocationService.getCurrentLatLng(context);
      if (ll == null) {
        throw Exception('Unable to get current location');
      }

      // Check if already marked today (using Firebase UID)
      final appData = Provider.of<AppDataService>(context, listen: false);
      final hasMarkedToday = await appData.hasMarkedAttendanceToday(uid);
      if (hasMarkedToday) {
        throw Exception('Attendance already marked today');
      }

      // Mark attendance with Firebase UID
      await appData.markAttendance(
        uid,
        ll.lat,
        ll.lng,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.attendanceMarkedSuccess)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.markAttendance)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              Text(
                l10n.markAttendanceAtCurrentLocation,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 20),
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLoading ? null : _markAttendance,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(l10n.markAttendance),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
