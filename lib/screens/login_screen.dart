import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/app_data_service.dart';
import '../services/user_provider.dart';
import 'dashboard_screen.dart';
import 'admin/admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers for input fields
  final TextEditingController _iqamaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _iqamaController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Enhanced login logic with Firestore integration
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    // Step 1: User se input lein
    final String iqamaNumber = _iqamaController.text.trim();
    final String password = _passwordController.text.trim();

    // Basic validation
    if (iqamaNumber.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Iqama and Password'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Loading shuru karein
    setState(() {
      _isLoading = true;
    });

    try {
      // Check if it's admin login
      if (iqamaNumber == 'admin' && password == 'admin123') {
        // Admin login successful - set user role
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.setUser(
          userId: 'admin',
          userRole: 'admin',
          userName: 'Administrator',
        );
        _navigateToAdminDashboard();
        return;
      }

      // Step 2: Iqama ko email format mein badlein
      final String emailForFirebase = '$iqamaNumber@sharq.com';
      print('Firebase ko yeh email bheja jaa raha hai: $emailForFirebase');

      // Step 3: Firebase se login karne ki koshish karein
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailForFirebase,
            password: password,
          );

      // Agar upar wali line mein error nahi aaya, to login kamyab hai
      print('LOGIN KAMYAB! User UID: ${userCredential.user?.uid}');

      // Step 4: Login kamyab hone par, user ka data Firestore se get karein
      if (userCredential.user != null) {
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('supervisors')
              .doc(userCredential.user!.uid)
              .get();

          if (userDoc.exists) {
            final userData = userDoc.data()!;
            final userRole = userData['role'] ?? 'supervisor';
            final userName = userData['name'] ?? 'Supervisor';
            final userArea = userData['area'] ?? '';

            print('User Role: $userRole');
            print('User Name: $userName');
            print('User Area: $userArea');

            // Set user role in UserProvider
            final userProvider = Provider.of<UserProvider>(
              context,
              listen: false,
            );
            userProvider.setUser(
              userId: iqamaNumber,
              userRole: userRole,
              userName: userName,
            );

            // Show success message
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Login Successful! Welcome, $userName'),
                  backgroundColor: Colors.green,
                ),
              );
            }

            // Navigate based on role
            if (userRole == 'admin') {
              _navigateToAdminDashboard();
            } else {
              _navigateToUserDashboard(userCredential.user);
            }
          } else {
            print('Error: User data not found in Firestore!');

            // Fallback: Create basic supervisor profile
            final userProvider = Provider.of<UserProvider>(
              context,
              listen: false,
            );
            userProvider.setUser(
              userId: iqamaNumber,
              userRole: 'supervisor',
              userName: 'Supervisor',
            );

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Login Successful! (Basic Profile)'),
                  backgroundColor: Colors.green,
                ),
              );
            }

            _navigateToUserDashboard(userCredential.user);
          }
        } catch (firestoreError) {
          print('Firestore Error: $firestoreError');

          // Fallback: Use basic supervisor profile
          final userProvider = Provider.of<UserProvider>(
            context,
            listen: false,
          );
          userProvider.setUser(
            userId: iqamaNumber,
            userRole: 'supervisor',
            userName: 'Supervisor',
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Login Successful! (Basic Profile)'),
                backgroundColor: Colors.green,
              ),
            );
          }

          _navigateToUserDashboard(userCredential.user);
        }
      }
    } on FirebaseAuthException catch (e) {
      // Agar login fail hua hai, to yahan error dikhayein
      print('LOGIN FAILED: ${e.message}');

      String errorMessage = 'Invalid Iqama or Password';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'User not found. Please check your Iqama number.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid Iqama number format.';
          break;
        case 'user-disabled':
          errorMessage = 'Account has been disabled. Contact administrator.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Failed: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Unexpected Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Loading khatam karein, chahe login kamyab ho ya fail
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue, Colors.lightBlue],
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
                        // App Logo
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.cleaning_services,
                            size: 64,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // App Title
                        const Text(
                          'Zahran Cleaning',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Management System',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 32),

                        // Iqama Number Field
                        TextFormField(
                          controller: _iqamaController,
                          decoration: InputDecoration(
                            labelText: 'Iqama Number',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.1),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter Iqama number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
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
                              return 'Please enter password';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () async {
                              final String iqamaNumber = _iqamaController.text
                                  .trim();
                              final String password = _passwordController.text
                                  .trim();

                              if (iqamaNumber.isEmpty || password.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please enter Iqama and Password',
                                    ),
                                  ),
                                );
                                return;
                              }

                              // Loading indicator shuru karein (agar aapne banaya hai)
                              // setState(() => _isLoading = true);

                              final String emailForFirebase =
                                  '$iqamaNumber@sharq.com';

                              try {
                                // Step 1: Firebase se login karein
                                final UserCredential userCredential =
                                    await FirebaseAuth.instance
                                        .signInWithEmailAndPassword(
                                          email: emailForFirebase,
                                          password: password,
                                        );

                                print(
                                  'LOGIN KAMYAB! User UID: ${userCredential.user?.uid}',
                                );

                                // Step 2: Login kamyab hone par, user ka data Firestore se get karein
                                if (userCredential.user != null) {
                                  final userDoc = await FirebaseFirestore
                                      .instance
                                      .collection('supervisors')
                                      .doc(userCredential.user!.uid)
                                      .get();

                                  if (userDoc.exists) {
                                    final userRole = userDoc.data()?['role'];
                                    print('User Role: $userRole');

                                    // Step 3: YEH HAI ASAL JADU! Role ke hisab se faisla karein
                                    if (userRole == 'admin') {
                                      // Agar user ADMIN hai, to Admin Dashboard par bhejein
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const AdminDashboardScreen(),
                                        ),
                                      );
                                    } else if (userRole == 'supervisor') {
                                      // Agar user SUPERVISOR hai, to Supervisor Dashboard par bhejein
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const DashboardScreen(),
                                        ),
                                      );
                                    } else {
                                      // Agar role ajeeb sa hai
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Error: Unknown user role.',
                                          ),
                                        ),
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Error: User profile not found.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              } on FirebaseAuthException catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Login Failed: Invalid Iqama or Password',
                                    ),
                                  ),
                                );
                              } finally {
                                // Loading indicator band karein (agar aapne banaya hai)
                                // if(mounted) setState(() => _isLoading = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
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
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Demo Credentials Info
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                            ),
                          ),
                          child: const Column(
                            children: [
                              Text(
                                'Demo Credentials:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Admin: iqama=admin, password=admin123',
                                style: TextStyle(fontSize: 12),
                              ),
                              Text(
                                'Supervisor: Use your assigned credentials',
                                style: TextStyle(fontSize: 12),
                              ),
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
