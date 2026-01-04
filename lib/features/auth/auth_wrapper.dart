import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_app/core/providers/auth_provider.dart';
import 'package:shopping_app/features/admin/home_admin.dart';
import 'package:shopping_app/features/admin/admin_login.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key}); // Keep const here

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    print('🔄 AuthWrapper - isLoading: ${authProvider.isLoading}, isLoggedIn: ${authProvider.isLoggedIn}, isAdmin: ${authProvider.isAdmin}');

    // Show loading
    if (authProvider.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // User is logged in
    if (authProvider.isLoggedIn) {
      // Admin goes to Admin Home
      if (authProvider.isAdmin) {
        print('👑 AuthWrapper - Navigating to HomeAdmin');
        return HomeAdmin(); // Remove const
      } 
      // User goes to User Home
      else {
        print('🏠 AuthWrapper - Navigating to HomeScreen');
        return HomeScreen(); // Remove const
      }
    }

    // User not logged in
    print('🔒 AuthWrapper - Showing User LoginScreen');
    return LoginScreen(); // Remove const
  }
}