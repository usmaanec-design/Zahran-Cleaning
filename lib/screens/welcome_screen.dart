// lib/screens/welcome_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/language_provider.dart';
import 'dashboard_screen.dart';
import 'admin/admin_login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.shade700, Colors.orange.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Language Toggle
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: () {
                        if (!langProvider.isArabic) langProvider.toggleLanguage();
                      },
                      child: Text("العربية", style: TextStyle(
                        color: Colors.white, 
                        fontWeight: langProvider.isArabic ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      )),
                    ),
                    const Text(" | ", style: TextStyle(color: Colors.white)),
                    InkWell(
                      onTap: () {
                        if (langProvider.isArabic) langProvider.toggleLanguage();
                      },
                      child: Text("English", style: TextStyle(
                        color: Colors.white, 
                        fontWeight: !langProvider.isArabic ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      )),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cleaning_services_rounded, size: 100, color: Colors.white),
                      const SizedBox(height: 20),
                      Text("Zahran Cleaning", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 80),

                      // Supervisor Panel Button
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen())),
                        icon: const Icon(Icons.person),
                        label: Text(l10n.supervisor), // Tarjume se
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Admin Panel Button
                      OutlinedButton.icon(
                        onPressed: () {
                          // Admin Login Screen par bhejein
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen()));
                        },
                        icon: const Icon(Icons.admin_panel_settings),
                        label: Text(l10n.admin), // Tarjuma shamil karna hoga
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 