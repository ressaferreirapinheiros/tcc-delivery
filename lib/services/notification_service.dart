import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationService {
  final _firestore = FirebaseFirestore.instance;
  String? _lastPedidiId;

  Future<void> initialize() async {
    print('Serviço de notificações iniciado');
  }
  Future<void> _sendWhatsAappMessage(String pedidoId, double total) async {
  const  numero = "5542998020748";

  final mensagem = Uri.encodeComponent(
    "Novo pedido recebido!*\n\n Pedido: #pedidoId\n Total: R\$ ${total.toStringAsFixed(2)}\n\nVerifique o painel de pedidos no sistemas"

  );

  final url = "https://wa.me/$numero?text=$mensagem";
  final uri = Uri.parse(url);

  if (await canLaunch(url)) {
    await launch(url);
    print("mensagem do pedido $pedidoId pronta no Whatsapp! ");
  } else {
    print("Não foi possivel abrir o whatsapp");
  }
}

void startListeningForNewOrders() {
  _firestore
  .collection('pedidos')
  .limit(1)
  .snapshots()
  .listen((snapshots) {
    if (snapshots.docs.isNotEmpty) {
      final lastPedidoDoc = snapshots.docs.first;
      final pedidoId = lastPedidoDoc.id;
      final novoPedido = lastPedidoDoc.data();
      final total = (novoPedido['total'] as num?)?.toDouble() ?? 0.0;

      if (_lastPedidiId != null && _lastPedidiId != pedidoId) {
        _sendWhatsAappMessage(pedidoId, total);
      }
      _lastPedidiId = pedidoId;
    }

  });
}
}