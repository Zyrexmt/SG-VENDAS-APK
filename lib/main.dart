import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/pedidos_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  // Garante que as ferramentas do Flutter estejam prontas antes de carregar o SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PedidosProvider()),
      ],
      child: const BancaPastelApp(),
    ),
  );
}

class BancaPastelApp extends StatelessWidget {
  const BancaPastelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banca de Pastel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE65C00), // Laranja
          primary: const Color(0xFFE65C00),
          secondary: const Color(0xFF2E7D32), // Verde
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE65C00),
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFE65C00),
          foregroundColor: Colors.white,
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: const Color(0xFFE65C00).withOpacity(0.2),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
