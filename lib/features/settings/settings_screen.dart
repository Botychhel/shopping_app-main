import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_app/features/auth/forgot_password_screen.dart';
import '/core/providers/auth_provider.dart' as app_auth;
import 'help_support_screen.dart';
import 'return_refund_screen.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
    });
  }

  Future<void> _saveNotificationSetting(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    setState(() {
      _notificationsEnabled = value;
    });
  }

  Future<void> _saveDarkModeSetting(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode_enabled', value);
    setState(() {
      _darkModeEnabled = value;
    });
    // You can implement theme switching logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: ListView(
        children: [
          // Account Settings
          _SettingsSection(
            title: 'Account Settings',
            children: [
              // _SettingsTile(
              //   icon: Icons.person,
              //   title: 'Edit Profile',
              //   subtitle: 'Update your personal information',
              //   onTap: () {
              //     // Navigate to profile edit
              //   },
              // ),
              _SettingsTile(
                icon: Icons.security,
                title: 'Change Password',
                subtitle: 'Update your account password',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordScreen(),
                    ),
                  );
                },
              ),
            ],
          ),

          // App Settings
          // _SettingsSection(
          //   title: 'App Settings',
          //   children: [
          //     _SettingsTile(
          //       icon: Icons.notifications,
          //       title: 'Notifications',
          //       subtitle: 'Manage your notification preferences',
          //       trailing: Switch(
          //         value: _notificationsEnabled,
          //         onChanged: _saveNotificationSetting,
          //         activeColor: Color(0xFFfd6f3e),
          //       ),
          //     ),
          //     _SettingsTile(
          //       icon: Icons.dark_mode,
          //       title: 'Dark Mode',
          //       subtitle: 'Switch between light and dark theme',
          //       trailing: Switch(
          //         value: _darkModeEnabled,
          //         onChanged: _saveDarkModeSetting,
          //         activeColor: Color(0xFFfd6f3e),
          //       ),
          //     ),
          //   ],
          // ),

          // Support & Information
          _SettingsSection(
            title: 'Support & Information',
            children: [
              _SettingsTile(
                icon: Icons.help_center,
                title: 'Help & Support',
                subtitle: 'Get help and contact support',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HelpSupportScreen(),
                    ),
                  );
                },
              ),
              _SettingsTile(
                icon: Icons.assignment_return,
                title: 'Return & Refund Policy',
                subtitle: 'Learn about our return and refund policies',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReturnRefundScreen(),
                    ),
                  );
                },
              ),
              // _SettingsTile(
              //   icon: Icons.description,
              //   title: 'Terms & Conditions',
              //   subtitle: 'Read our terms and conditions',
              //   onTap: () {
              //     // Navigate to terms and conditions
              //   },
              // ),
              // _SettingsTile(
              //   icon: Icons.privacy_tip,
              //   title: 'Privacy Policy',
              //   subtitle: 'Learn how we protect your data',
              //   onTap: () {
              //     // Navigate to privacy policy
              //   },
              // ),
              _SettingsTile(
                icon: Icons.info,
                title: 'About',
                subtitle: 'App version and information',
                onTap: () {
                  _showAboutDialog(context);
                },
              ),
            ],
          ),

          // Actions
          // _SettingsSection(
          //   title: 'Actions',
          //   children: [
          //     _SettingsTile(
          //       icon: Icons.logout,
          //       title: 'Logout',
          //       subtitle: 'Sign out of your account',
          //       textColor: Colors.red,
          //       iconColor: Colors.red,
          //       onTap: () {
          //         _showLogoutConfirmation(context);
          //       },
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About Shopping App'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shopping App v1.0.0'),
            SizedBox(height: 8),
            Text('Your one-stop shopping destination'),
            SizedBox(height: 8),
            Text('Developed with ❤️ using Flutter'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  // void _showLogoutConfirmation(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text('Logout'),
  //       content: Text('Are you sure you want to logout?'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.pop(context);
  //             Provider.of<app_auth.AppAuthProvider>(
  //               context,
  //               listen: false,
  //             ).signOut();
  //           },
  //           child: Text('Logout', style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? textColor;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Color(0xFFfd6f3e)),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
