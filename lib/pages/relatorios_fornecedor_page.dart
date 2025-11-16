import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RelatoriosFornecedorPage extends StatefulWidget {
  final String fornecedorId;

  const RelatoriosFornecedorPage({super.key, required this.fornecedorId});

  @override
  State<RelatoriosFornecedorPage> createState() =>
      _RelatoriosFornecedorPageState();
}

class _RelatoriosFornecedorPageState extends State<RelatoriosFornecedorPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  double totalFaturado = 0;
  int pedidosFinalizados = 0;
  int pedidosCancelados = 0;
  int totalPedidos = 0;

  bool loading = true;

  Future<void> carregarRelatorios() async {
    try {
      final snapshot = await _firestore
          .collection("pedidos")
          .where("fornecedorId", isEqualTo: widget.fornecedorId)
          .get();

      double soma = 0;
      int finalizados = 0;
      int cancelados = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();

        soma += (data["total"] ?? 0).toDouble();

        if (data["status"] == "finalizado") finalizados++;
        if (data["status"] == "cancelado") cancelados++;
      }

      setState(() {
        totalFaturado = soma;
        pedidosFinalizados = finalizados;
        pedidosCancelados = cancelados;
        totalPedidos = snapshot.docs.length;
        loading = false;
      });
    } catch (e) {
      print("Erro ao carregar relatórios: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    carregarRelatorios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Relatórios do Fornecedor"),
        backgroundColor: Colors.red,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Resumo Geral",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                
                  _buildCard(
                    title: "Total Faturado",
                    value: "R\$ ${totalFaturado.toStringAsFixed(2)}",
                    icon: Icons.monetization_on,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),

               
                  _buildCard(
                    title: "Total de Pedidos",
                    value: "$totalPedidos",
                    icon: Icons.list_alt,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),

                  _buildCard(
                    title: "Pedidos Finalizados",
                    value: "$pedidosFinalizados",
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),

     
                  _buildCard(
                    title: "Pedidos Cancelados",
                    value: "$pedidosCancelados",
                    icon: Icons.cancel,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),

                  const SizedBox(height: 20),
                  const Text(
                    "Gráficos (em construção...)",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 50),

                  Center(
                    child: const Text(
                      "Mais gráficos e análise detalhada podem ser adicionados.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.13),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.4), width: 1.2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.8),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
