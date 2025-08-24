import 'package:flutter/material.dart';

class CustomTopPanel extends StatefulWidget {
  final bool isArabic;
  final Function(bool) onLanguageChanged;
  final VoidCallback onAbout;
  final VoidCallback onContact;
  final VoidCallback onSignOut;
  final VoidCallback onAdminPanel;

  const CustomTopPanel({
    super.key,
    required this.isArabic,
    required this.onLanguageChanged,
    required this.onAbout,
    required this.onContact,
    required this.onSignOut,
    required this.onAdminPanel,
  });

  @override
  State<CustomTopPanel> createState() => _CustomTopPanelState();
}

class _CustomTopPanelState extends State<CustomTopPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.65, end: 1.0)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_blink);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final appName = widget.isArabic ? 'زهران' : 'ZAHRAN';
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
    return SizedBox(
      height: 110,
      child: Stack(
        children: [
          // Top row: app name (without brush) and Sign Out on the right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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
              _signOutButton(isMobile: isMobile),
            ],
          ),

          // Centered decorative Bismillah text (overlay)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: Center(child: _bismillahText()),
            ),
          ),

          // Bottom-left: blinking globe (toggle language) + small About / Contact / Admin
          Positioned(
            left: 0,
            bottom: 0,
            child: FadeTransition(
              opacity: _opacity,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _globeButton(),
                  const SizedBox(width: 10),
                  _smallPanelButton(
                    icon: Icons.info_outline,
                    label: widget.isArabic ? 'حول' : 'About',
                    onTap: widget.onAbout,
                  ),
                  const SizedBox(width: 8),
                  _smallPanelButton(
                    icon: Icons.contact_mail,
                    label: widget.isArabic ? 'اتصل' : 'Contact',
                    onTap: widget.onContact,
                  ),
                  const SizedBox(width: 8),
                  _smallPanelButton(
                    icon: Icons.admin_panel_settings,
                    label: widget.isArabic ? 'إدارة' : 'Admin',
                    onTap: widget.onAdminPanel,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVertical(BuildContext context, String appName, bool isMobile) {
    return SizedBox(
      height: 160,
      child: Stack(
        children: [
          // Title centered at top
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 4.0),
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
          ),

          // Centered decorative Bismillah text (overlay)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: Center(child: _bismillahText()),
            ),
          ),
          // Sign out near top-right
          Positioned(
            right: 0,
            top: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _signOutButton(isMobile: isMobile),
              ],
            ),
          ),
          // Bottom-left small action buttons with blinking (with globe)
          Positioned(
            left: 0,
            bottom: 0,
            child: FadeTransition(
              opacity: _opacity,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _globeButton(),
                  const SizedBox(width: 10),
                  _smallPanelButton(
                    icon: Icons.info_outline,
                    label: widget.isArabic ? 'حول' : 'About',
                    onTap: widget.onAbout,
                  ),
                  const SizedBox(width: 8),
                  _smallPanelButton(
                    icon: Icons.contact_mail,
                    label: widget.isArabic ? 'اتصل' : 'Contact',
                    onTap: widget.onContact,
                  ),
                  const SizedBox(width: 8),
                  _smallPanelButton(
                    icon: Icons.admin_panel_settings,
                    label: widget.isArabic ? 'إدارة' : 'Admin',
                    onTap: widget.onAdminPanel,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Replaced language switcher with a single globe icon button (toggles language)
  Widget _globeButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => widget.onLanguageChanged(!widget.isArabic),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.public, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _smallPanelButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white70,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white70, size: 16),
      label: Text(label),
    );
  }

  Widget _signOutButton({required bool isMobile}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepOrange,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 1,
      ),
      onPressed: widget.onSignOut,
      child: Text(widget.isArabic ? 'تسجيل الخروج' : 'Sign Out'),
    );
  }

  // Bright, beautiful Bismillah phrase in the center
  Widget _bismillahText() {
    const phrase = 'بِسْمِ ٱللّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
    return Text(
      phrase,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        shadows: [
          Shadow(color: Colors.white.withOpacity(0.95), blurRadius: 12, offset: Offset(0, 0)),
          Shadow(color: Colors.white.withOpacity(0.7), blurRadius: 24, offset: Offset(0, 0)),
          Shadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
    );
  }
}
