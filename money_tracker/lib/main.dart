import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'cubit/transaksi_cubit.dart';
import 'pages/splash_page.dart';
import 'pages/home_page.dart';
import 'pages/tambah_page.dart';
import 'pages/edit_page.dart';
import 'models/transaksi_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransaksiCubit(),
      child: MaterialApp(
        title: 'Money Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF0F3460),
          useMaterial3: true,
          brightness: Brightness.light,
          appBarTheme: const AppBarTheme(
            scrolledUnderElevation: 0,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashPage(),
          '/home': (_) => const HomePage(),
          '/tambah': (_) => const TambahPage(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/edit') {
            final transaksi = settings.arguments as TransaksiModel;
            return MaterialPageRoute(
              builder: (_) => EditPage(transaksi: transaksi),
            );
          }
          return null;
        },
      ),
    );
  }
}
