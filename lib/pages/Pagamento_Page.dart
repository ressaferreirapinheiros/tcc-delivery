import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:massas_delivery_app_novo/models/carrinho.dart';
import 'package:massas_delivery_app_novo/models/pedido.dart';
import 'package:massas_delivery_app_novo/models/produto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';
import 'acompanhar_pedidos_page.dart';
import 'dart:convert';


class PedidosService{
  final FirebaseFirestore_db = FirebaseFirestore.instance;
  

  

  Future<void> salvarPedido(Pedido pedido) async {
    await FirebaseFirestore_db.collection('pedidos').doc(pedido.id).set(pedido.toMap());
    }
  }
class Pagamentopage extends StatefulWidget{
  final String usuario;
  final double total;
  final List<Produto> carrinho;
  final String enderecoCompleto;
  final String observacoes;
  final String metodoPagamento;
  final String? trocoPara;
  final String metodoPagamentoSelecionado;
  final String fornecedorId;
  

   const Pagamentopage({super.key,
   required this.total,
   required this.carrinho,
   required this.usuario,
   required this.enderecoCompleto,
   required this.observacoes,
   required this.trocoPara, 
   required this.metodoPagamento,
   required this.metodoPagamentoSelecionado,
   required this.fornecedorId,
   });
   
   @override
   State<Pagamentopage> createState() => _PagamentopageState();
}
class _PagamentopageState extends State<Pagamentopage> {
  
  Timer? _timer;
  int _tempoRestanteSegundos = 300;
  String? _ultimoPedidoId;
  
  get canLau => null;
  
  //função para caucular o Crc16-CCITT

  String calcularCRC16(String payload) {
    final bytes = latin1.encode(payload);

    int crc = 0xFFFF;
    
    for (int byte in bytes) {
      crc = crc ^ (byte <<8);
      for (int j = 0; j < 8; j++) {
        if ((crc & 0x8000) !=0) {
          crc = (crc << 1) ^ 0x1021;
        } else {
          crc <<= 1;
        }
        crc &= 0xFFFF;
      }
    }
    return crc.toRadixString(16).padLeft(4, '0'). toUpperCase();
  }
  @override
 void initState() {
  super.initState();
  _startTimer();
 }

 void _startTimer() {
  _timer = Timer.periodic( Duration(seconds: 1), (timer) {
    if (_tempoRestanteSegundos > 0) {
      setState(() {
        _tempoRestanteSegundos--;
      });
    } else {
      timer.cancel();
    }
  });
 }
    @override 
    void dispose() {
      _timer?.cancel();
      super.dispose();
    
    }
    String _formatarTempo(int segundos) {
      final minutes = (segundos ~/60).toString().padLeft(2, '0');
      final seconds = (segundos % 60).toString().padLeft(2, '0');
      return '$minutes:$seconds';
    }
  Future<void> confirmarPagamento(BuildContext context) async {
    String pedidoId = const Uuid().v4();

    print('--- ID DO PEDIDO CRIADO: $pedidoId');
    
    Pedido novoPedido = Pedido(
      id: pedidoId, 
      cliente: widget.usuario,
      fornecedorId: widget.fornecedorId,
      produtos: widget.carrinho, 
      total: widget.total,
      status:'Aguardando Confirmação', 
      data: DateTime.now(),
      enderecoEntrega: widget.enderecoCompleto,
      observacoes: widget.observacoes, 
      metodoPagamento: widget.metodoPagamentoSelecionado,
      trocoPara: widget.trocoPara
      );
      _ultimoPedidoId = pedidoId;

      //Salvar no Firebase

      await FirebaseFirestore.instance
      .collection('pedidos')
      .doc(pedidoId)
      .set(novoPedido.toMap());

      print('--- ID DO PEDIDO NAVEGADO: $pedidoId');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => AcompanharPedidosPage(pedidoId: pedidoId))
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ultimoPedidoId', pedidoId);

      //mostrar menssagem 
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pagamento realizado com sucesso!')),
        );

        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => AcompanharPedidosPage(pedidoId: pedidoId),
          ),
        );
      }
  @override 
  Widget build(BuildContext context) {
final String chavePix ='08175824956';
final String nome = 'Andressa Pinheiros';
final String cidade = 'Boa ventura ';
final String valor = widget.total.toStringAsFixed(2);

// montar o payload sem CRC
String merchantAccountInfo = '0014br.gov.bcb.pix' +
'01' + chavePix.length.toString().padLeft(2, '0') + chavePix;
String payload = '000201'
'26' + merchantAccountInfo.length.toString().padLeft(2, '0') + merchantAccountInfo +
'52040000'
'5303986'
'54' + valor.length.toString().padLeft(2, '0') + valor +
'5802BR'
'59' + nome.length.toString().padLeft(2, '0') + nome +
'60' + cidade.length.toString().padLeft(2, '0') + cidade +
'62070503***'
'6304';

//calcular CRC e finaliza payload
String crc = calcularCRC16(payload);
String payloadFinal = payload + crc;
    return Scaffold(
      appBar: AppBar(
        title: Text ('Pagamento'),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
          children: [
            Text(
              'Total a pagar:R\$ ${widget.total.toStringAsFixed(2)}',
          style: TextStyle(fontSize: 18, fontWeight:FontWeight.bold),
            ),
            SizedBox(height: 30),
             
             //Botão de Dúvidas 
             ElevatedButton.icon(
             icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white),
             label: const Text('Tirar dúvidas antes de pagar',
             style: TextStyle(fontWeight:  FontWeight.bold, color: Colors.white, fontSize: 16),
             
             ),
             style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey,
              padding: const EdgeInsets.symmetric(vertical:15, horizontal:20),
             ),
             onPressed: () async {
              const numeroVendedor = '5542998020748';

              final mensagemOriginal =
              "Olá! tenho algumas dúvidas sobre meu pedido."
              "O total é R\$ ${widget.total.toStringAsFixed(2)}."
              "Poderia me ajudar antes de eu finalizar o pagamento?";

              final mensagem = Uri.encodeComponent(mensagemOriginal);
              final Uri url = Uri.parse("https://wa.me/$numeroVendedor?text=$mensagem");

              try {
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Não foi possivel abrir o whatsapp'))
                  );
                }
              } catch (e) {
                print('Erro ao abrir whatsap para dúvidas $e');

              }

             }),
         
            //Lista de produtos
            SizedBox(
              height: 150,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.carrinho.length,
                itemBuilder:(context, index){
                  final item = widget.carrinho[index];
                  return ListTile(
                    title:Text(item.nome),
                    subtitle:Text('Quantidade: ${item.quantidade}'),
                    trailing: Text('R\$ ${item.preco.toStringAsFixed(2)}')
                  );
                }
              ),
            ),
            const Divider(),
            Text(
              'Pagar via pix',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              'Tempo Restante:${_formatarTempo(_tempoRestanteSegundos)}',
              style:  TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color:Colors.red),
            ),

            //QR Code
            Padding(
              padding: const EdgeInsets.symmetric(vertical:  20.0),
            child: Center(
              child: QrImageView(
              data: payloadFinal,
              version: QrVersions.auto,
              size: 200.0,
              ),
            )
            ),
            
            ElevatedButton.icon(
              icon: Icon(Icons.copy,
              color: Colors.white,
              ),
              label: Text('Copiar chave pix',
              style: TextStyle(fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 16
              ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
          
              ),
              onPressed: (){
                //copiar chave pix para area de transferencia
                Clipboard.setData(ClipboardData(text: payloadFinal));
                ScaffoldMessenger.of(context). showSnackBar(
                  SnackBar(content: Text('Chave pix copiada')),
                  );
                },
              ),
                const SizedBox(height: 30),

              // Botão Whatsapp
              ElevatedButton.icon(
                icon:const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white),
                label: const Text('Falar com vendedor',
                style: TextStyle(fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 16
                ),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                onPressed: () async {
                  try {
                  await confirmarPagamento(context);
                  final numeroVendedor = '5542998020748';
                  final mensagem = Uri.encodeComponent("Óla! acabei de fazer meu pedido via pix. \n\n "+
                  "*Id do Pedido: $_ultimoPedidoId*\n" +
                  "*Total: R\$ ${widget.total.toStringAsFixed(2)}*\n\n" 
                  
                  );
                  
                  final Uri url =Uri.parse("https://wa.me/$numeroVendedor?text=$mensagem");

            if (await canLaunchUrl(url)) {                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
                    await launchUrl(url, mode: LaunchMode.externalApplication );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Não foi possivel abrir o Whatsap')),
                      );
                    }
                  } catch (e) {
                    print('Erro ao confirmar pagamento: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao finalizar pedido: $e'))
                    );
                  }
                }
              )
            ]
          )
        )
      )
    );
  }
}
               
  
   
   

             
  
    
  
  

  
  
 