import 'package:flutter/material.dart';
import 'screens/home_page.dart';
import 'screens/nova_transacao_page.dart';
import 'screens/transaction_details_page.dart';
import 'screens/editar_transacao_page.dart';
import 'screens/mapa_despesas_page.dart';
import 'screens/sensor_page.dart';
import 'screens/login_page.dart';
import 'screens/models/transacao.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minhas Transações',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          primary: Colors.green[700],
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute(builder: (_) => const LoginPage());
        }

        if (settings.name == '/home') {
          return MaterialPageRoute(builder: (_) => const HomePage());
        }

        if (settings.name == '/nova_transacao') {
          return MaterialPageRoute(builder: (_) => const NovaTransacaoPage());
        }

        if (settings.name == '/transaction_details') {
          final transacao = settings.arguments as Transacao;
          return MaterialPageRoute(
            builder: (_) => TransactionDetailsPage(transacao: transacao),
          );
        }

        if (settings.name == '/editar_transacao') {
          final transacao = settings.arguments as Transacao;
          return MaterialPageRoute(
            builder: (_) => EditarTransacaoPage(transacao: transacao),
          );
        }

        if (settings.name == '/mapa_despesas') {
          return MaterialPageRoute(
              builder: (_) => const MapaDespesasPage());
        }

        if (settings.name == '/sensor') {
          return MaterialPageRoute(builder: (_) => const SensorPage());
        }

        return null;
      },
    );
  }
}
