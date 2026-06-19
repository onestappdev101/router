import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/home_repository.dart';
import 'provider/controllers/home_controller.dart';
import 'view/screens/home/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeController>(
          create: (_) => HomeController(HomeRepository())..loadHomeData(),
        ),
      ],
      child: MaterialApp(
        title: 'ONEST Router Solution',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
