import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_app/core/providers/auth_provider.dart';
import 'package:shopping_app/core/providers/cart_provider.dart';
import 'package:shopping_app/core/providers/order_provider.dart';
import 'package:shopping_app/core/providers/payment_provider.dart';
import 'package:shopping_app/features/auth/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          print('🎯 MyApp Consumer - isLoggedIn: ${authProvider.isLoggedIn}');
          return MaterialApp(
            title: 'Shopping App',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              useMaterial3: true,
            ),
            home: AuthWrapper(),
          );
        },
      ),
    );
  }
}
