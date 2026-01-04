// lib/pages/login_screen.dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_app/core/services/auth_service.dart';
import 'package:shopping_app/features/admin/admin_login.dart';
import 'package:shopping_app/features/auth/register_screen.dart';
import 'package:shopping_app/features/home/home_screen.dart';
import 'package:shopping_app/features/auth/forgot_password_screen.dart';
import 'package:shopping_app/core/providers/auth_provider.dart' as app_auth;
import '../../widgets/support_widget.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onSignUpPressed;

  const LoginScreen({Key? key, this.onSignUpPressed}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<app_auth.AuthProvider>(
        context,
        listen: false,
      );
      await authProvider.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Show success message
      _showSuccessSnackBar('Login successful!');

      // Wait for auth state to update
      await Future.delayed(const Duration(seconds: 2));

      // If still on login screen and user is logged in BUT NOT admin, navigate to user home
      if (context.mounted && authProvider.isLoggedIn && !authProvider.isAdmin) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => HomeScreen()),
          (route) => false,
        );
      }
      // If user is admin, they shouldn't be logging in through user login
      else if (authProvider.isAdmin) {
        _showErrorSnackBar('Admin should use admin login');
        await authProvider.signOut();
      }
    } catch (e) {
      _showErrorSnackBar('Login failed. Please check your credentials.');
    } finally {
      if (context.mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message, style: TextStyle(fontSize: 14))),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message, style: TextStyle(fontSize: 14))),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 4),
      ),
    );
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No account found with this email';
        case 'wrong-password':
          return 'Incorrect password';
        case 'invalid-email':
          return 'Please enter a valid email address';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'too-many-requests':
          return 'Too many attempts. Try again later';
        default:
          return 'Login failed: ${error.message}';
      }
    }
    return 'Login failed: ${error.toString()}';
  }

  // Future<void> _loginWithGoogle() async {
  //   if (_isLoading) return;

  //   setState(() {
  //     _isLoading = true;
  //   });

  //   try {
  //     final authService = AuthService();
  //     final user = await authService.signInWithGoogle();

  //     if (user != null) {
  //       print('✅ Google sign in successful: ${user.email}');

  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         if (mounted) {
  //           Navigator.pushReplacementNamed(context, '/home');
  //         }
  //       });
  //     } else {
  //       setState(() => _isLoading = false);
  //     }
  //   } catch (e) {
  //     print('❌ Google login error: $e');
  //     if (mounted) {
  //       setState(() => _isLoading = false);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Google login failed: ${e.toString()}'),
  //           backgroundColor: Colors.red,
  //           duration: Duration(seconds: 3),
  //         ),
  //       );
  //     }
  //   }
  // }

  void _navigateToSignUp() {
    if (widget.onSignUpPressed != null) {
      widget.onSignUpPressed!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => RegisterScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: 80, left: 20, right: 20, bottom: 20),
          child: Column(
            children: [
              // Header
              Image.asset('images/login.png', height: 150),
              SizedBox(height: 20),
              Text('Welcome Back', style: AppWidget.boldTextFeildStyle()),
              SizedBox(height: 8),
              Text(
                'Sign in to continue',
                style: AppWidget.lightTextFeildStyle(),
              ),
              SizedBox(height: 15),

              // Login Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Email Field
                    _buildTextField(
                      label: 'Email',
                      controller: _emailController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      prefixIcon: Icons.email,
                    ),
                    SizedBox(height: 20),

                    // Password Field
                    _buildPasswordField(),
                    SizedBox(height: 15),

                    // Forgot Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ForgotPasswordScreen(),
                                  ),
                                );
                              },
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: Color(0xFFfd6f3e),
                            // decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                            // fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),

                    // Login Button
                    _buildLoginButton(),

                    // OR Divider
                    // _buildOrDivider(),

                    // Google Sign In
                    // _buildGoogleSignInButton(),

                    // Sign Up Link
                    _buildSignUpLink(),

                    SizedBox(height: 15),
                    _buildAdminLogin(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ADD THIS METHOD:
  Widget _buildAdminLogin() {
    return TextButton(
      onPressed: _isLoading
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AdminLogin()),
              ); // Go back to LoginChoiceScreen
            },
      child: Text(
        'Admin Login',
        style: TextStyle(
          color: Colors.grey[600],
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    required IconData prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppWidget.semiboldTextFeildStyle()),
        SizedBox(height: 10),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Color(0xFFF4F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(prefixIcon, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Password', style: AppWidget.semiboldTextFeildStyle()),
        SizedBox(height: 10),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Color(0xFFF4F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(Icons.lock, color: Colors.grey),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _login,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _isLoading ? Colors.grey : Color(0xFFfd6f3e),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: _isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'LOGIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(child: Divider()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('OR', style: TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Divider()),
        ],
      ),
    );
  }

  // Widget _buildGoogleSignInButton() {
  //   return OutlinedButton(
  //     onPressed: _isLoading ? null : _loginWithGoogle,
  //     style: OutlinedButton.styleFrom(
  //       foregroundColor: Colors.black,
  //       side: BorderSide(color: Colors.grey),
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //       padding: EdgeInsets.all(16),
  //     ),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Image.asset('images/google.png', height: 24, width: 24),
  //         SizedBox(width: 10),
  //         Text('Sign in with Google'),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildSignUpLink() {
    return Padding(
      padding: EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Don't have an account? "),
          GestureDetector(
            onTap: _isLoading ? null : _navigateToSignUp,
            child: Text(
              'Sign Up',
              style: TextStyle(
                color: Color(0xFFfd6f3e),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
