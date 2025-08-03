import 'package:flutter/material.dart';

class CustomTopPanel extends StatelessWidget {
  final bool isArabic;
  final Function(bool) onLanguageChanged;
  final VoidCallback onAbout;
  final VoidCallback onContact;
  final VoidCallback onSignIn;
  final VoidCallback onAiChat;
  final VoidCallback onAdminPanel;

  const CustomTopPanel({
    super.key,
    required this.isArabic,
    required this.onLanguageChanged,
    required this.onAbout,
    required this.onContact,
    required this.onSignIn,
    required this.onAiChat,
    required this.onAdminPanel,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final appName = isArabic ? 'زهران' : 'ZAHRAN';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: isMobile
          ? _buildVertical(context, appName, isMobile)
          : _buildHorizontal(context, appName, isMobile),
    );
  }

  Widget _buildHorizontal(BuildContext context, String appName, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Row(
            children: [
              const Icon(
                Icons.cleaning_services,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  appName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 22 : 28,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.end,
            children: [
              _buildLanguageSwitcher(),
              const SizedBox(width: 8),
              _buildPanelButton(
                icon: Icons.info_outline,
                label: isArabic ? 'حول' : 'About',
                onTap: onAbout,
              ),
              _buildPanelButton(
                icon: Icons.contact_mail,
                label: isArabic ? 'اتصل' : 'Contact',
                onTap: onContact,
              ),
              _buildPanelButton(
                icon: Icons.chat_bubble_outline,
                label: isArabic ? 'المساعد الذكي' : 'AI Assistant',
                onTap: onAiChat,
              ),
              _buildPanelButton(
                icon: Icons.admin_panel_settings,
                label: isArabic ? 'إدارة' : 'Admin',
                onTap: onAdminPanel,
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.deepOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onSignIn,
                child: Text(
                  isArabic ? 'تسجيل الدخول' : 'Sign In',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVertical(BuildContext context, String appName, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cleaning_services, color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                appName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 22 : 28,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildLanguageSwitcher(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _buildPanelButton(
              icon: Icons.info_outline,
              label: isArabic ? 'حول' : 'About',
              onTap: onAbout,
            ),
            _buildPanelButton(
              icon: Icons.contact_mail,
              label: isArabic ? 'اتصل' : 'Contact',
              onTap: onContact,
            ),
            _buildPanelButton(
              icon: Icons.chat_bubble_outline,
              label: isArabic ? 'المساعد الذكي' : 'AI Assistant',
              onTap: onAiChat,
            ),
            _buildPanelButton(
              icon: Icons.admin_panel_settings,
              label: isArabic ? 'إدارة' : 'Admin',
              onTap: onAdminPanel,
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: onSignIn,
              child: Text(
                isArabic ? 'تسجيل الدخول' : 'Sign In',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLanguageSwitcher() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => onLanguageChanged(false),
          child: Text(
            'English',
            style: TextStyle(
              color: Colors.white,
              fontWeight: !isArabic ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
              decoration: !isArabic ? TextDecoration.underline : null,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(width: 1, height: 18, color: Colors.white54),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => onLanguageChanged(true),
          child: Text(
            'العربية',
            style: TextStyle(
              color: Colors.white,
              fontWeight: isArabic ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
              decoration: isArabic ? TextDecoration.underline : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanelButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(label),
    );
  }
}
