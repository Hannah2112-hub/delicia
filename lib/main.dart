import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 

import 'managers/cart_manager.dart';
import 'managers/user_manager.dart';
import 'screens/splash_screen.dart';
import 'screens/home_page.dart';
import 'screens/cart_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartManager()),
        ChangeNotifierProvider(create: (_) => UserManager()), // 👈 Añadido
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Delicia App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9C6ADE)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        routes: {
          HomePage.routeName: (_) => const HomePage(),
          '/cart': (_) => const CartScreen(),
          '/login': (_) => const LoginScreen(),
        },
      ),
    );
  }
}
