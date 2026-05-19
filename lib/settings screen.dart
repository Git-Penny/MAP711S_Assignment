import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'login_screen.dart';

/* =========================
   SETTINGS SCREEN
   ========================= */

class SettingsScreen extends StatefulWidget {
  final String role;

  const SettingsScreen({
    super.key,
    required this.role,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification toggles
  bool pushNotifications = true;
  bool serviceReminders = true;
  bool checkInAlerts = false;

  // Display preferences
  bool darkMode = true;
  bool compactView = false;

  // Change password controllers
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;
  bool isSavingPassword = false;

  String appVersion = "1.0.0";

  /* =========================
     CHANGE PASSWORD DIALOG
     ========================= */

  void _showChangePasswordDialog() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1A2E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.white12),
              ),
              title: const Row(
                children: [
                  Icon(Icons.lock_outline, color: Colors.deepPurpleAccent, size: 22),
                  SizedBox(width: 10),
                  Text("Change Password", style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogTextField(
                    controller: currentPasswordController,
                    label: "Current Password",
                    obscure: obscureCurrent,
                    onToggle: () => setDialogState(() => obscureCurrent = !obscureCurrent),
                  ),
                  const SizedBox(height: 14),
                  _dialogTextField(
                    controller: newPasswordController,
                    label: "New Password",
                    obscure: obscureNew,
                    onToggle: () => setDialogState(() => obscureNew = !obscureNew),
                  ),
                  const SizedBox(height: 14),
                  _dialogTextField(
                    controller: confirmPasswordController,
                    label: "Confirm New Password",
                    obscure: obscureConfirm,
                    onToggle: () => setDialogState(() => obscureConfirm = !obscureConfirm),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: isSavingPassword
                      ? null
                      : () async {
                          if (newPasswordController.text != confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Passwords do not match")),
                            );
                            return;
                          }
                          if (newPasswordController.text.length < 6) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Password must be at least 6 characters")),
                            );
                            return;
                          }

                          setDialogState(() => isSavingPassword = true);

                          // Simulate save — replace with actual DB call
                          await Future.delayed(const Duration(seconds: 1));

                          setDialogState(() => isSavingPassword = false);

                          if (!mounted) return;
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Password updated successfully ✓")),
                          );
                        },
                  child: isSavingPassword
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _dialogTextField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility : Icons.visibility_off,
            color: Colors.white54,
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  /* =========================
     ABOUT DIALOG
     ========================= */

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white12),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(Icons.car_repair, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              "Valentine's Garage",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Version $appVersion",
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              "A complete garage management system for tracking vehicles, services, and mechanics.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white12),
            const SizedBox(height: 8),
            const Text(
              "MAP711S Assignment\n© 2025 All rights reserved",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close", style: TextStyle(color: Colors.deepPurpleAccent)),
          )
        ],
      ),
    );
  }

  /* =========================
     CLEAR DATA DIALOG
     ========================= */

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white12),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22),
            SizedBox(width: 10),
            Text("Clear App Data", style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          "This will permanently delete all vehicles, services, and reports. This action cannot be undone.",
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("App data cleared")),
              );
            },
            child: const Text("Clear"),
          ),
        ],
      ),
    );
  }

  /* =========================
     LOGOUT
     ========================= */

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /* =========================
     BUILD
     ========================= */

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.white12),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [

          /* =========================
             PROFILE CARD
             ========================= */

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.deepPurple.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.role.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.deepPurpleAccent.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.role == "admin"
                                ? "Administrator"
                                : widget.role == "manager"
                                    ? "Manager"
                                    : "Mechanic",
                            style: const TextStyle(
                              color: Colors.deepPurpleAccent,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white54),
                    tooltip: "Logout",
                    onPressed: _logout,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          /* =========================
             ACCOUNT
             ========================= */

          _sectionHeader("Account"),

          _settingsTile(
            icon: Icons.lock_outline,
            iconColor: Colors.deepPurpleAccent,
            title: "Change Password",
            subtitle: "Update your login password",
            onTap: _showChangePasswordDialog,
          ),

          if (widget.role == "admin" || widget.role == "manager")
            _settingsTile(
              icon: Icons.manage_accounts_outlined,
              iconColor: Colors.blueAccent,
              title: "Manage Users",
              subtitle: "Add or remove mechanics & managers",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Navigate to Mechanics screen to manage users")),
                );
              },
            ),

          const SizedBox(height: 8),

          /* =========================
             NOTIFICATIONS
             ========================= */

          _sectionHeader("Notifications"),

          _toggleTile(
            icon: Icons.notifications_outlined,
            iconColor: Colors.orangeAccent,
            title: "Push Notifications",
            subtitle: "Receive general app alerts",
            value: pushNotifications,
            onChanged: (val) => setState(() => pushNotifications = val),
          ),

          _toggleTile(
            icon: Icons.build_circle_outlined,
            iconColor: Colors.tealAccent,
            title: "Service Reminders",
            subtitle: "Get notified about pending services",
            value: serviceReminders,
            onChanged: (val) => setState(() => serviceReminders = val),
          ),

          _toggleTile(
            icon: Icons.local_shipping_outlined,
            iconColor: Colors.amberAccent,
            title: "Check-In Alerts",
            subtitle: "Alert when a vehicle is checked in",
            value: checkInAlerts,
            onChanged: (val) => setState(() => checkInAlerts = val),
          ),

          const SizedBox(height: 8),

          /* =========================
             DISPLAY
             ========================= */

          _sectionHeader("Display"),

          _toggleTile(
            icon: Icons.dark_mode_outlined,
            iconColor: Colors.purpleAccent,
            title: "Dark Mode",
            subtitle: "Use dark background throughout the app",
            value: darkMode,
            onChanged: (val) => setState(() => darkMode = val),
          ),

          _toggleTile(
            icon: Icons.view_compact_outlined,
            iconColor: Colors.cyanAccent,
            title: "Compact View",
            subtitle: "Show more items with reduced spacing",
            value: compactView,
            onChanged: (val) => setState(() => compactView = val),
          ),

          const SizedBox(height: 8),

          /* =========================
             DATA & STORAGE
             ========================= */

          if (widget.role == "admin") ...[
            _sectionHeader("Data & Storage"),

            _settingsTile(
              icon: Icons.download_outlined,
              iconColor: Colors.greenAccent,
              title: "Export Reports",
              subtitle: "Download all reports as CSV",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Exporting reports...")),
                );
              },
            ),

            _settingsTile(
              icon: Icons.delete_sweep_outlined,
              iconColor: Colors.redAccent,
              title: "Clear App Data",
              subtitle: "Permanently delete all stored data",
              onTap: _showClearDataDialog,
              titleColor: Colors.redAccent,
            ),

            const SizedBox(height: 8),
          ],

          /* =========================
             ABOUT
             ========================= */

          _sectionHeader("About"),

          _settingsTile(
            icon: Icons.info_outline,
            iconColor: Colors.white54,
            title: "About Valentine's Garage",
            subtitle: "Version $appVersion",
            onTap: _showAboutDialog,
          ),

          _settingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: Colors.white54,
            title: "Privacy Policy",
            subtitle: "View our data & privacy information",
            onTap: () {},
          ),

          const SizedBox(height: 24),

          /* =========================
             LOGOUT BUTTON
             ========================= */

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text(
                "Logout",
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _logout,
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /* =========================
     SECTION HEADER WIDGET
     ========================= */

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.deepPurpleAccent,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  /* =========================
     SETTINGS TILE WIDGET
     ========================= */

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.deepPurple.withOpacity(0.15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white07),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: titleColor ?? Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white24, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /* =========================
     TOGGLE TILE WIDGET
     ========================= */

  Widget _toggleTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white07),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.deepPurpleAccent,
            ),
          ],
        ),
      ),
    );
  }
}
