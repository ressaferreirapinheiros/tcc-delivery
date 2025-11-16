import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:massas_delivery_app_novo/models/pedido.dart';
import 'package:massas_delivery_app_novo/pages/acompanhar_pedidos_page.dart';
import 'package:massas_delivery_app_novo/models/produto.dart';
import 'package:massas_delivery_app_novo/pages/Pagamento_Page.dart';




class CarrinhoPage extends StatefulWidget {
  final String usuarioId;
  final List<Produto> carrinho;
  final String fornecedorId;
  const CarrinhoPage({
    super.key, 
    required this.usuarioId,
    required this.carrinho,
    required this.fornecedorId,
     });

  @override
  State<CarrinhoPage> createState() => _CarrinhoPageState();
}

class _CarrinhoPageState extends State<CarrinhoPage> {
  final TextEditingController _enderecoController = TextEditingController();
  final TextEditingController _observacoesController = TextEditingController();
  String? _metodoPagamentoSelecionado;
  String? _trocoPara;
  final _uuid = const Uuid();

  @override
  void dispose() {
    _enderecoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _salvarPedidoEmDinheiro(BuildContext context, double total) async {
    if (_enderecoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, informe o endereço completo para finalizar o pedido')),
      );
      return;
    }

    final pedidoId = _uuid.v4();
    final novoPedido = Pedido(
      id: pedidoId,
      cliente: widget.usuarioId,
     fornecedorId: widget.fornecedorId,
      produtos: List.from(widget.carrinho),
      total: total,
      status: 'Aguardando Confirmação',
      data: DateTime.now(),
      metodoPagamento: 'dinheiro',
      enderecoEntrega: _enderecoController.text.trim(),
      observacoes: _observacoesController.text.trim(),
      trocoPara: _trocoPara,
    );

    try {
      await FirebaseFirestore.instance.collection('pedidos').doc(pedidoId).set(novoPedido.toMap());
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ultimoPedidoId', pedidoId);

      if (mounted) {
        setState(() {
           widget.carrinho.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido em dinheiro realizado com sucesso')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => AcompanharPedidosPage(pedidoId: pedidoId),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao finalizar pedido em dinheiro: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double total = (widget.carrinho.isNotEmpty)
      ? widget.carrinho.fold(0, (soma, item) => soma + item.preco * (item.quantidade ?? 1))
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Carrinho"),
        backgroundColor: Colors.redAccent,
      ),
      body: widget.carrinho.isEmpty
          ? const Center(
              child: Text(
                "Seu carrinho está vazio",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Itens do Pedido:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 250,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount:widget.carrinho.length,
                      itemBuilder: (context, index) {
                        final item = widget.carrinho[index];
                        final int quantidade = item.quantidade ?? 1;
                        final double subtotal = item.preco * quantidade;

                        return Card(
                          color: Colors.white.withOpacity(0.95),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(item.nome),
                            subtitle: Text(
                                "R\$ ${item.preco.toStringAsFixed(2)} x $quantidade = R\$ ${subtotal.toStringAsFixed(2)}"),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                               widget.carrinho.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Detalhes da Entrega:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _enderecoController,
                    decoration: const InputDecoration(
                      labelText: 'Endereço Completo (Rua, Número, Bairro, Cidade)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _observacoesController,
                    decoration: const InputDecoration(
                      labelText: 'Observações (Ponto de referência, portaria, etc)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),

                  const Divider(height: 30),

                  const Text(
                    'Método de pagamento:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RadioListTile<String>(
                        title: const Text('Dinheiro na Entrega'),
                        value: 'dinheiro',
                        groupValue: _metodoPagamentoSelecionado,
                        onChanged: (value) {
                          setState(() {
                            _metodoPagamentoSelecionado = value;
                          });
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Pix'),
                        value: 'pix',
                        groupValue: _metodoPagamentoSelecionado,
                        onChanged: (value) {
                          setState(() {
                            _metodoPagamentoSelecionado = value;
                          });
                        },
                      ),

                      // Exibir campo de troco se o dinheiro for selecionado
                      if (_metodoPagamentoSelecionado == 'dinheiro')
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 10),
                          child: TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Troco para quanto? (opcional)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              _trocoPara = value;
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
      bottomNavigationBar: widget.carrinho.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total: R\$ ${total.toStringAsFixed(2)}',
                    style:
                        const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (_enderecoController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Por favor, informe o endereço completo')),
                        );
                        return;
                      }

                      if (_metodoPagamentoSelecionado == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Por favor, selecione o método de pagamento')),
                        );
                        return;
                      }

                      final endereco = _enderecoController.text.trim();
                      final observacoes = _observacoesController.text.trim();
                      final metodo = _metodoPagamentoSelecionado!;

                      if (metodo == 'pix') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Pagamentopage(
                              carrinho: List.from(widget.carrinho),
                              total: total,
                              usuario: widget.usuarioId,
                              fornecedorId: widget.fornecedorId,
                              enderecoCompleto: endereco,
                              observacoes: observacoes,
                              metodoPagamento: metodo,
                              trocoPara: _trocoPara, metodoPagamentoSelecionado: '',
                            ),
                          ),
                        );
                      } else if (metodo == 'dinheiro') {
                        _salvarPedidoEmDinheiro(context, total);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 5,
                    ),
                    child: const Text(
                      "Finalizar Pedido",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
