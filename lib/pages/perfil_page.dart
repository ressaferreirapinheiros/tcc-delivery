import 'package:flutter/material.dart';
import 'package:massas_delivery_app_novo/models/usuario.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PerfilPage extends StatefulWidget {
  final Usuario usuario;

  const PerfilPage({super.key, required this.usuario});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  late TextEditingController nomeController;
  late TextEditingController emailController;
  late TextEditingController telefoneController;
  late TextEditingController enderecoController;

  @override
  void initState() {
    super.initState();
    nomeController = TextEditingController(text: widget.usuario.nome );
    emailController = TextEditingController(text: widget.usuario.email );
    telefoneController = TextEditingController(text: widget.usuario.telefone );
    enderecoController = TextEditingController(text: widget.usuario.endereco );
  }

  void salvarPerfil() {
    setState(() {
      widget.usuario.nome = nomeController.text;
      widget.usuario.email = emailController.text;
      widget.usuario.telefone = telefoneController.text;
      widget.usuario.endereco = enderecoController.text;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil atualizado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void sairDaConta() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.redAccent),
          labelText: label,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: const Text(
          "Meu Perfil",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // FOTO DO USUÁRIO
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.deepOrange.shade100,
                  backgroundImage:
                      const AssetImage("assets/imagens/perfil.png"),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.camera_alt,
                      color: Colors.white, size: 20),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // CAMPOS DE PERFIL
            buildTextField(
                controller: nomeController, label: "Nome", icon: Icons.person),
            buildTextField(
                controller: emailController, label: "E-mail", icon: Icons.email),
            buildTextField(
                controller: telefoneController,
                label: "Telefone",
                icon: Icons.phone),
            buildTextField(
                controller: enderecoController,
                label: "Endereço",
                icon: Icons.location_on),

            const SizedBox(height: 25),

            // BOTÃO SALVAR
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save_alt, color: Colors.white),
                label: const Text(
                  "Salvar Alterações",
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: salvarPerfil,
              ),
            ),

            const SizedBox(height: 16),

            // BOTÃO SAIR
            TextButton.icon(
              onPressed: sairDaConta,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text(
                "Sair da Conta",
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
