import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:massas_delivery_app_novo/models/produto.dart';

class Pedido {
  final String id;
  final String cliente;
  final List<Produto> produtos;
  final double total;
  String status;
  final DateTime data;
  final String enderecoEntrega;
  final String observacoes;
  final String? trocoPara;
  final String fornecedorId;
  final String? metodoPagamento;

  Pedido ({
    required this.id,
    required this.cliente,
    required this.produtos,
    required this.total,
    required this.status,
    required this.data,
    required this.metodoPagamento,
    required this.enderecoEntrega,
    required this.observacoes, 
    required this.trocoPara,
    required this.fornecedorId
  });

  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'usuarioId': cliente,
      'produtos': produtos.map((p) => p.toMap()).toList(),
      'total':total,
      'status': status,
      'data': Timestamp.fromDate(data),
      'enderecoEntrega': enderecoEntrega,
      'observacoes': observacoes,
      'metodopagamento': metodoPagamento ?? '', 
      'fornecedorId': fornecedorId,
      'trocoPara': trocoPara ?? '', 
    };
  }

  
  factory Pedido.fromMap(Map<String, dynamic> map) {
    
  
    final listaProdutos = (map['produtos'] as List<dynamic>?)
      ?.map((itemMap) => Produto.fromMap(itemMap as Map<String, dynamic>))
      .toList() ?? [];

    DateTime dataPedido;
    final dataDoMap = map['data'];
    if (dataDoMap is Timestamp) {
      dataPedido = dataDoMap.toDate();
    } else {
      dataPedido = DateTime.tryParse(dataDoMap.toString()) ?? DateTime.now(); 
    }
    
    return Pedido(
      id: (map['id'] as String?) ?? 'N/A', 
      cliente: (map['usuarioId'] as String?) ?? 'Desconhecido',
      produtos: listaProdutos, 
      total: (map['total'] as num?)?.toDouble() ?? 0.0, 
      status: (map['status'] as String?) ?? 'Pendente', 
      data: dataPedido,
      enderecoEntrega: (map['enderecoEntrega'] as String?) ?? 'Endereço não informado',
      observacoes: (map['observacoes'] as String?) ?? '',
      metodoPagamento: map['metodopagamento'] as String?, 
      trocoPara: map['trocoPara'] as String?,
      fornecedorId: map['fornecedorId'] ?? '',
      
     
    );
  }

  get clienteNome => null;
}