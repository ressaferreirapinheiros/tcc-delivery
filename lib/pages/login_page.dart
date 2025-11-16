import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:massas_delivery_app_novo/pages/registro_page.dart'; // Importe a RegistroPage para o link.
// Certifique-se de importar o arquivo da Home Page/Dashboard aqui.
// import 'package:massas_delivery_app_novo/pages/home_page.dart'; 


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Mantemos apenas Email e Senha para Login
  final emailController = TextEditingController();
  final senhaController = TextEditingController();

  bool esconderSenha = true;
  bool carregando = false;

  // Função para traduzir erros do Firebase (mantida)
  String traduzirErroFirebase(String codigoErro) {
    switch (codigoErro) {
      case 'invalid-email':
        return 'O e-mail irformado é inválido.';
      case 'user-not-found':
        return 'Usuário não encontrado para este e-mail.';
      case 'wrong-password':
        return 'Senha incorreta.';
      case 'invalid-credential':
        return 'Credenciais inválidas. Verifique seu email e senha.';
      default:
        return 'Ocorreu um erro inesperado. Tente novamente.';
    }
  }

  // Lógica de Login (Substituindo Registro)
  Future<void> _fazerLogin() async {
    if (emailController.text.isEmpty || senhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, preencha o e-mail e a senha.'),
        ),
      );
      return;
    }

    setState(() => carregando = true);

    try {
      // 🔑 FUNÇÃO PRINCIPAL DE LOGIN
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: senhaController.text.trim(),
      );

      // 🏆 Login bem-sucedido. Navegar para a tela principal/Home
      if (!mounted) return;
      
      // *** ATENÇÃO: SUBSTITUA '/home' PELA ROTA DA SUA TELA PRINCIPAL (EX: '/dashboard' ou '/fornecedor-home') ***
      Navigator.pushReplacementNamed(context, '/home'); 

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // Exibe o erro traduzido
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(traduzirErroFirebase(e.code)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: ${e.toString()}'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/imagens/papel_parede.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            color: Colors.white.withOpacity(0.2),
          ),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 350,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF0000),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.white,
                      blurRadius: 12,
                      offset: Offset(2, 4),
                    )
                  ],
                ),
                child: Column( // CORREÇÃO ESTRUTURAL
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ÍCONE DE LOGIN
                    const FaIcon(FontAwesomeIcons.userCircle, // Ícone de login/usuário
                        size: 64, color: Colors.deepOrange),
                    const SizedBox(height: 16),
                    const Text(
                      'Acessar Conta',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.black87),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        labelStyle: TextStyle(color: Colors.black87),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Senha
                    TextField(
                      controller: senhaController,
                      obscureText: esconderSenha,
                      style: const TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        labelStyle: const TextStyle(color: Colors.black87),
                        filled: true,
                        fillColor: Colors.white,
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            esconderSenha
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              esconderSenha = !esconderSenha;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Botão ENTRAR
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: carregando ? null : _fazerLogin, // Chama a função de Login
                        child: carregando
                            ? const CircularProgressIndicator(
                                color: Colors.black, // Corrigido para melhor contraste
                              )
                            : const Text(
                                'Entrar',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  letterSpacing: 1.2,
                                  color: Colors.black,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Link para REGISTRO
                    TextButton(
                      onPressed: () {
                        // Navega para a tela de registro
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegistroPage()),
                        );
                      },
                      child: const Text(
                        'Não tem uma conta? Registrar', // Texto alterado
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}