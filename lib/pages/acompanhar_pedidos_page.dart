import 'package:flutter/material.dart';
import 'package:massas_delivery_app_novo/models/pedido.dart'; 
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AcompanharPedidosPage extends StatefulWidget {
  final  String pedidoId;
  

  const AcompanharPedidosPage({super.key, required this.pedidoId});

  @override
  State<AcompanharPedidosPage> createState() => _AcompanharPedidosPageState();
}

class _AcompanharPedidosPageState extends State<AcompanharPedidosPage> {

  final String _numeroSuporte = '+5542998020748';

  Future<void> _falarComSuporte(String pedidoId) async {
    // ignore: unused_local_variable
    final String url = Uri.encodeComponent(
      "Olá! Preciso de ajuda com pedido $pedidoId"
      
    );

    final String numero = _numeroSuporte.replaceAll('+','55').replaceAll('9802','0748');

    final Uri Url = Uri.parse("https://wa.me/$numero?text=$mensagem");

    
    if (await canLaunchUrl(Url)) {
      await launchUrl(Url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possivel abrir o whatsapp. tente ligar.')),
          );
      }
    }

  }
  @override
void initState(){
  super.initState();
  print('Buscar pedido com ID: ${widget.pedidoId}');
}

  
  
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pago':
      case 'aguardando confirmação':
      return Colors.blueGrey;
      case 'entregue':
        return Colors.green;
      case 'em preparo':
        return Colors.blue;
      case 'a caminho':
        return Colors.orange;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  Widget _builItensCard(Pedido pedido) {
    if (pedido.produtos.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start ,
          children: [
            const Text(
              'Itens do Pedido',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const Divider(height: 20),
            ...pedido.produtos.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantidade}x ${item.nome}',
                        style: TextStyle(fontSize: 15, color: Colors.grey[800]),
                      )
                    ),
                    Text(
                      'R\$ ${item.preco.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 15, fontWeight:FontWeight.w500 ),
                    )
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
Widget _buildStatusCard(Color statusColor, Pedido pedido) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.access_time_filled, color: statusColor, size: 30),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Atual',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  pedido.status ?? 'Status Indefinido',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildDetalhesCard(Pedido pedido) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const Divider(height: 20),
            _buildDetailRow('Nº do Pedido:', pedido.id.substring(0, 8).toUpperCase()),
            _buildDetailRow('Data/Hora:', _formatDate(pedido.data)),
            _buildDetailRow('Forma de Pagamento:', pedido.metodoPagamento ?? 'Não Informado'),
            _buildDetailRow(
              'Valor Total:', 
              'R\$ ${pedido.total.toStringAsFixed(2)}', 
              isTotal: true
            ),
            
          ],
        ),
      ),
    );
  }

  
  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? Colors.redAccent : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString()
        .padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  
  final List<String> _etapas = [
    'Aguardando Confirmação',
    'Em Preparo',
    'A Caminho',
    'Entregue',
  ];
  
  get mensagem => null;
  int _getEtapaAtualIndex(String status) {
    return _etapas.indexWhere((etapa) => etapa.toLowerCase() == status.toLowerCase());
  }
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
      .collection('pedidos')
      .doc(widget.pedidoId)
      .snapshots(),
      builder: (context, snapshot){
              if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
              ),
            );
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Scaffold(
              appBar:AppBar(
                title: const Text(
                  'Acompanhar pedido',
                  style: TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.redAccent,
              ),
              body: const Center(
                child: Text('O pedido não existe ou foi cancelado')
              ),
            );
          }
          //converter o documento em um objeto pedido
          final pedidoData = snapshot.data!.data()!;
          final Pedido pedido = Pedido.fromMap(pedidoData);
          print('Status lido do Firebase: ${pedidoData}');
          print('Numero de produtos lidos: ${pedido.produtos.length}');

          
          final statusColor = _getStatusColor(pedido.status ?? 'Desconhecido');
          final etapaAtual = _getEtapaAtualIndex(pedido.status ?? 'Aguardando confirmação');
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Acompanhar Pedido #${pedido.id.substring(0,6).toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
              ),
              backgroundColor: Colors.redAccent,
              iconTheme: const IconThemeData(color: Colors.white),
              centerTitle: true,
              elevation:0,
            ),
            backgroundColor: Colors.grey[50],
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(statusColor, pedido),
                  const SizedBox(height: 20),
                  const SizedBox(height: 20),
                  _builItensCard(pedido),
                  const SizedBox(height: 20),
                  _buildDetalhesCard( pedido),
                   const  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.support_agent, color: Colors.redAccent),
                      label: const Text('Falar com o suporte',
                      style: TextStyle(color: Colors.redAccent),
                      ),
                      onPressed: () {
                        _falarComSuporte(widget.pedidoId);

                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color:Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ]
              )
              )
            );
      }
      );
      }
}
  
      
  

  
  