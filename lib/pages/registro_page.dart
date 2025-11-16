import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:massas_delivery_app_novo/pages/registro_page.dart';

import 'package:flutter/material.dart';


class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage>{
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenha = TextEditingController();

  bool esconderSenha = true;
  bool esconderConfirmarSenha = true;
  bool carregando = false;

  String traduzirErroFirebase(String codigoErro) {
    switch(codigoErro) {
      case 'invalid-email':
      return 'O e-mail irformado é invalido.';
      case 'email-already-in-use':
      return 'Este e-mail ja está em uso.';
      case 'weak-password':
      return 'A senha é muito fraca';
      case 'user-not-found':
      return 'Usuário não encontrado.';
      case 'wrong-password':
      return 'Senha incorreta.';
      default:
      return 'Ocorreu um erro inesperado. Tente novamente.';
    }
  }

  bool validarSenha(String senha) {
    final regex =
     RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d) (?=.*[@$!%*?&]).{8,}&');
    return regex.hasMatch(senha);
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
                )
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
                  ]
                ),
              
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(FontAwesomeIcons.userPlus,
              size: 64, color: Colors.deepOrange),
              const SizedBox(height: 16),
              const Text(
                'Crie sua Conta',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              //nome
              TextField(
                controller: nomeController,
                style: const TextStyle( color:Colors.black87),
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  labelStyle: TextStyle(color: Colors.black87),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              //Email
              TextField(
                controller: emailController,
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
              //Senha
              TextField(
                controller: senhaController,
                obscureText: esconderSenha,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  labelStyle: const TextStyle(color:Colors.black87),
                  filled: true,
                  fillColor: Colors.white,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon:Icon(esconderSenha
                    ? Icons.visibility_off
                    :Icons.visibility
                    ),
                    onPressed: (){
                      setState(() {
                        esconderSenha = !esconderSenha;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),
              // Confirmar Senha
              TextField(
                 controller: confirmarSenha,
                 obscureText: esconderConfirmarSenha,
                 decoration: InputDecoration(
                  labelText: 'Confirmar senha',
                  labelStyle: const TextStyle(color: Colors.black87),
                  filled: true,
                  fillColor: Colors.white,
                  border:const OutlineInputBorder(),
                  suffixIcon: IconButton( 
                    icon: Icon( esconderConfirmarSenha
                    ? Icons.visibility_off
                    : Icons.visibility),
                   
                  
                    onPressed: (){
                    setState(() {
                      esconderConfirmarSenha = 
                      !esconderConfirmarSenha;
                    });
                  }, 
                   
                 ),
                  
                  ),
                 ),


              
              const SizedBox(height: 24),
              // Botão Registrar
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
                onPressed: carregando
                ? null
                : ()async{
                  if(nomeController.text.isEmpty||
                  emailController.text.isEmpty ||
                  senhaController.text.isEmpty ||
                  confirmarSenha.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Por favor preencha os campos'),
                      ),
                      );
                      return;
                  }
                  if (senhaController.text != confirmarSenha.text) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('As senhas não coincidem.'),
                        ),
                        );
                        return;
                  }
                 

                  try {
                    UserCredential userCredential =
                    await FirebaseAuth.instance.createUserWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: senhaController.text.trim()
                      );

                      //salvar no banco

                      await FirebaseFirestore.instance
                      .collection("usuarios")
                      .doc(userCredential.user!.uid)
                      .set({
                        "nome": nomeController.text.trim(),
                        "email": emailController.text.trim(),
                        "tipo": "cliente"

                      });
                      if (!mounted) return;
                      Navigator.pushReplacementNamed(context, '/login');

                      if(!mounted) return;
                      Navigator.pushReplacementNamed(context, '/login');
                      
                          
                  }catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        ),
                        );
                  } finally { 
                    if (mounted)
                    setState(() => carregando = false);
                      
                  }
                  },
                child: carregando
                ?CircularProgressIndicator(
                  color: Colors.white,
                )
                : const Text(
                  'Registrar',
                  style: TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 1.2,
                  color: Colors.black,
                  ),
                ),
              ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: const Text(
                  'Já tem uma conta? Entrar',
                  style: TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),    
        ),
      )
    )
  ]
)
);
}
}