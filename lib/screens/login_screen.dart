// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zahrancleaning/screens/sign_up_screen';
import 'package:zahrancleaning/services/language_provider.dart';

import '../services/app_data_service.dart';
import '../services/user_provider.dart';
import '../auth_service.dart';
import '../models/user.dart';
import 'dashboard_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import '../l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _iqamaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = true;

  String _normalize(String input) {
    // Trim, lowercase, and remove zero-width/non-breaking spaces
    final cleaned = input
        .trim()
        .replaceAll('\u200f', '')
        .replaceAll('\u200e', '')
        .replaceAll('\u00A0', '')
        .toLowerCase();
    return cleaned;
  }

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  @override
  void dispose() {
    _iqamaController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Load saved IQAMA and password
  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIqama = prefs.getString('iqamaNumber') ?? '';
    final savedPassword = prefs.getString('password') ?? '';

    setState(() {
      _iqamaController.text = savedIqama;
      _passwordController.text = savedPassword;
    });
  }

  // Save credentials if "Remember Me" is checked
  Future<void> _saveCredentials(String iqama, String password) async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('iqamaNumber', iqama);
      await prefs.setString('password', password);
    } else {
      await prefs.remove('iqamaNumber');
      await prefs.remove('password');
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final bool isArabic = l10n.localeName == 'ar';
    final String iqamaNumber = _iqamaController.text.trim();
    final String password = _passwordController.text.trim();
    final String normIqama = _normalize(iqamaNumber);
    final String normPassword = _normalize(password);

    if (iqamaNumber.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseEnterIqamaAndPassword),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);

      // Admin login from same screen:
      // Consider admin when iqama is 'admin' OR 'admin@sharq.com'.
      // Use the entered password to sign into Firebase; fallback to anonymous if it fails.
      final String adminEmail = 'admin@sharq.com';
      final bool isAdminIqama = normIqama == 'admin' || iqamaNumber.toLowerCase() == adminEmail;
      if (isAdminIqama) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.setUser(
          userId: 'admin',
          userRole: 'admin',
          userName: 'Administrator',
          userNameAr: 'المدير',
        );

        await authService.signIn(
          AppUser(
            id: 'admin',
            name_en: 'Administrator',
            name_ar: 'المدير',
            role: 'admin',
            area: '',
            email: '',
          ),
        );

        // Also sign in to Firebase Auth so Storage/Firestore have permissions
        try {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: adminEmail,
            password: password,
          );
        } on FirebaseAuthException catch (e) {
          if (e.code == 'user-not-found') {
            // Create the admin user on first run if it doesn't exist
            if (password.length >= 6) {
              await FirebaseAuth.instance.createUserWithEmailAndPassword(
                email: adminEmail,
                password: password,
              );
            } else {
              await FirebaseAuth.instance.signInAnonymously();
            }
          } else if (e.code == 'wrong-password' || e.code == 'invalid-credential' || e.code == 'user-disabled') {
            // Fallback to anonymous auth so admin can still operate with authenticated context
            await FirebaseAuth.instance.signInAnonymously();
          } else {
            // For network/too-many-requests and other transient issues, also fallback to anonymous
            await FirebaseAuth.instance.signInAnonymously();
          }
        }

        await _saveCredentials(iqamaNumber, password); // Save admin credentials
        _navigateToAdminDashboard();
        return;
      }

      final String emailForFirebase = '$iqamaNumber@sharq.com';

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: emailForFirebase,
        password: password,
      );

      if (userCredential.user != null) {
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('supervisors')
              .doc(userCredential.user!.uid)
              .get();

          String userRole = 'supervisor';
          String userNameEn = 'Supervisor';
          String userNameAr = 'مشرف';
          String userArea = '';

          if (userDoc.exists) {
            final userData = userDoc.data()!;
            userRole = userData['role'] ?? 'supervisor';
            userNameEn = userData['name_en'] ?? 'Supervisor';
            userNameAr = userData['name_ar'] ?? 'مشرف';
            userArea = userData['area'] ?? '';
          }

          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setUser(
            userId: iqamaNumber,
            userRole: userRole,
            userName: userNameEn,
            userNameAr: userNameAr,
          );

          await authService.signIn(
            AppUser(
              id: iqamaNumber,
              name_en: userNameEn,
              name_ar: userNameAr,
              role: userRole,
              area: userArea,
              email: emailForFirebase,
            ),
          );

          await _saveCredentials(iqamaNumber, password); // Save supervisor credentials

          if (mounted) {
            final displayName = isArabic ? userNameAr : userNameEn;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${l10n.loginSuccessful} $displayName'),
                backgroundColor: Colors.green,
              ),
            );
          }

          if (userRole == 'admin') {
            _navigateToAdminDashboard();
          } else {
            _navigateToUserDashboard(userCredential.user);
          }
        } catch (firestoreError) {
          // Fallback basic profile
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setUser(
            userId: iqamaNumber,
            userRole: 'supervisor',
            userName: 'Supervisor',
            userNameAr: 'مشرف',
          );

          await authService.signIn(
            AppUser(
              id: iqamaNumber,
              name_en: 'Supervisor',
              name_ar: 'مشرف',
              role: 'supervisor',
              area: '',
              email: emailForFirebase,
            ),
          );

          await _saveCredentials(iqamaNumber, password); // Save fallback credentials

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.loginSuccessfulBasicProfile),
                backgroundColor: Colors.green,
              ),
            );
          }

          _navigateToUserDashboard(userCredential.user);
        }
      }
    } on FirebaseAuthException catch (e) {
      final l10n = AppLocalizations.of(context)!;
      String errorMessage = l10n.invalidIqamaOrPassword;

      switch (e.code) {
        case 'user-not-found':
          errorMessage = l10n.userNotFound;
          break;
        case 'wrong-password':
          errorMessage = l10n.incorrectPassword;
          break;
        case 'invalid-email':
          errorMessage = l10n.invalidIqamaFormat;
          break;
        case 'user-disabled':
          errorMessage = l10n.accountDisabled;
          break;
        case 'too-many-requests':
          errorMessage = l10n.tooManyAttempts;
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.loginFailed}: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.loginFailed}: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToAdminDashboard() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
    );
  }

  void _navigateToUserDashboard(dynamic user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  void _navigateToSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
Provider.of<LanguageProvider>(context);
    return Scaffold(
       appBar: AppBar(
      backgroundColor: Colors.orange,
      elevation: 0,
      
      actions: [
        Consumer<LanguageProvider>(
          builder: (context, langProvider, _) => IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: () => langProvider.toggleLanguage(),
          ),
        ),
      ],
    ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange, Colors.deepOrange],
          ),
        ),

        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.cleaning_services,
                            size: 64,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.managementSystem,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _iqamaController,
                          decoration: InputDecoration(
                            labelText: l10n.iqamaNumber,
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.1),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.pleaseEnterIqamaNumber;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: l10n.password,
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.1),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.pleaseEnterPassword;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? true;
                                });
                              },
                            ),
                            Text(l10n.rememberMe),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    l10n.login,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.notRegistered),
                            TextButton(
                              onPressed: _navigateToSignup,
                              child: Text(
                                l10n.signUp,
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                l10n.demoCredentials,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(height: 4),
                             
                              Text(l10n.supervisorCredentials),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
