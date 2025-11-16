import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pedido.dart';

class PedidosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> salvarPedido( Pedido pedido) async {
    try {
      await _db.collection('pedidos').doc(pedido.id).set(pedido.toMap());
    } catch (e) {
      throw Exception("Erro ao salvar pedido: $e");
    }
  }

}