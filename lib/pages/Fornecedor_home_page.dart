import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:massas_delivery_app_novo/models/usuario.dart';
import 'package:massas_delivery_app_novo/models/pedido.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:massas_delivery_app_novo/pages/login_page.dart'; // Adicionado para o logout

class FornecedorHomePage extends StatefulWidget {
  final Usuario usuario;

  const FornecedorHomePage({super.key, required this.usuario});

  @override
  State<FornecedorHomePage> createState() => _FornecedorHomePageState();
}

class _FornecedorHomePageState extends State<FornecedorHomePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Atualiza o status do pedido
  Future<void> atualizarStatus(Pedido pedido, String novoStatus) async {
    try {
      await _firestore.collection('pedidos').doc(pedido.id).update({
        'status': novoStatus,
      });
      if (mounted) {
        setState(() {
          pedido.status = novoStatus;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao atualizar status: $e")),
        );
      }
    }
  }

  // Helper para cores de status
  Color getStatusColor(String status) {
    switch (status) {
      case 'pendente':
        return Colors.orange;
      case 'em preparo':
        return Colors.blue;
      case 'finalizado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Helper para Cards de Resumo (AGORA DENTRO DO STATE)
  Widget _cardInfo(String titulo, int valor, Color cor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            valor.toString(),
            style: const TextStyle(
                fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            style: const TextStyle(fontSize: 14, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Painel do Fornecedor",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Sair",
            onPressed: () async {
              // Adicionado logout do Firebase Auth
              await FirebaseAuth.instance.signOut(); 
              // Navega de volta para a tela de login
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginPage())
                 
                  );
                }
              }
            ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: "Relatórios",
            onPressed: () {
              Navigator.pushNamed(context, '/relatorios');
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('pedidos')
            .where('fornecedor', isEqualTo: widget.usuario.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!.docs
              .map((doc) => Pedido.fromMap(doc.data() as Map<String, dynamic>))
              .toList();

          int aguardando =
              pedidos.where((p) => p.status == "pendente").length;
          int preparando =
              pedidos.where((p) => p.status == "em preparo").length;
          int finalizados =
              pedidos.where((p) => p.status == "finalizado").length;

          // CORREÇÃO ESTRUTURAL: SingleChildScrollView deve ter um CHILD: Column
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column( // <-- CHAVE CRÍTICA
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [ // <-- CHAVE CRÍTICA
                const Text(
                  "📊 Resumo de Pedidos",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                  children: [
                    _cardInfo("Aguardando", aguardando, Colors.orange),
                    _cardInfo("Preparando", preparando, Colors.blue),
                    _cardInfo("Finalizados", finalizados, Colors.green),
                  ],
                ),
                const SizedBox(height: 25),
                const Text(
                  "📦 Pedidos Recentes",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                // Lista de Pedidos (ExpansionTile)
                ...pedidos.map((pedido) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                    child: ExpansionTile(
                      title: Text("Pedido #${pedido.id.substring(0, 6)}"),
                      subtitle: Text(
                        "Status: ${pedido.status}",
                        style: TextStyle(color: getStatusColor(pedido.status)),
                      ),
                      // Aqui você pode adicionar os detalhes e botões de ação
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Text("Status atual: ${pedido.status}", style: TextStyle(fontWeight: FontWeight.bold, color: getStatusColor(pedido.status))),
                        ),
                        // Botões de Ação de Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            TextButton(
                              onPressed: pedido.status == 'pendente' 
                                  ? () => atualizarStatus(pedido, 'em preparo') 
                                  : null,
                              child: const Text('Iniciar Preparo', style: TextStyle(color: Colors.blue)),
                            ),
                            TextButton(
                              onPressed: pedido.status == 'em preparo' 
                                  ? () => atualizarStatus(pedido, 'finalizado') 
                                  : null,
                              child: const Text('Finalizar', style: TextStyle(color: Colors.green)),
                            ),
                            TextButton(
                              onPressed: pedido.status != 'cancelado' && pedido.status != 'finalizado'
                                  ? () => atualizarStatus(pedido, 'cancelado') 
                                  : null,
                              child: const Text('Cancelar', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ), 
          ); 
        }, 
      ), 
    ); 
  }
}