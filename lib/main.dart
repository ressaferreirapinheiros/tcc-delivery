import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:massas_delivery_app_novo/models/usuario.dart';
import 'package:massas_delivery_app_novo/pages/Fornecedor_home_page.dart';
import 'package:massas_delivery_app_novo/pages/registro_page.dart';
import 'package:massas_delivery_app_novo/pages/relatorios_fornecedor_page.dart';
import '';

import 'package:massas_delivery_app_novo/pages/carrinho_page.dart';
import 'package:massas_delivery_app_novo/pages/home_page.dart';
import 'package:massas_delivery_app_novo/pages/login_page.dart';
import 'package:massas_delivery_app_novo/services/notification_service.dart';
import 'firebase_options.dart';

final NotificationService _notificationService = NotificationService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await _notificationService.initialize();
  _notificationService.startListeningForNewOrders();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Usuário fictício só para inicializar a tela
    final usuarioDemo = Usuario(
      id: "fornecedor_demo",
      nome: "Fornecedor Teste",
      email: "fornecedor@email.com",
      telefone: "",
      endereco: "",
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Massas Delivery',
      theme: ThemeData(primarySwatch: Colors.amber),
      // Tela inicial sem login
      home: FornecedorHomePage(usuario: usuarioDemo),
      routes: {
        "/login": (context) => const LoginPage(),
        "/registrar": (context) => const RegistroPage(),
        "/relatorios": (context) => const RelatoriosFornecedorPage(fornecedorId: '',),
        "/home": (context) => HomePage(usuario: usuarioDemo),
        "/carrinho": (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
          return CarrinhoPage(
            usuarioId: usuarioDemo.id,
            carrinho: args['carrinho'] ?? '',
            fornecedorId: args['fornecedorId'] ?? '',
          );
        },
      },
    );
  }
  
  fornecedorHomePage({required Usuario usuario}) {}
}