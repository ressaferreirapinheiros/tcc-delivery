import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:massas_delivery_app_novo/models/pedido.dart';
import 'package:massas_delivery_app_novo/pages/Pagamento_Page.dart';
import 'acompanhar_pedidos_page.dart';
import 'package:massas_delivery_app_novo/pages/perfil_page.dart';
import 'carrinho_page.dart';
import 'package:massas_delivery_app_novo/pages/login_page.dart';
import 'package:massas_delivery_app_novo/models/usuario.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'package:massas_delivery_app_novo/models/produto.dart';



class HomePage extends StatefulWidget {
  final Usuario usuario;
  const HomePage({super.key, required this.usuario});

  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  late final List<Widget> _pages;
  final ScrollController _scrollController = ScrollController();

  late FocusNode _focusNode;
  List<Produto> carrinho  = [];

  int _doces = 0;
  int _salgados = 0;
  final int _pageSize = 6;

  @override
void initState() {
  super.initState();
  _focusNode = FocusNode();
  _pages =[
     CarrinhoPage(usuarioId: widget.usuario.id,
     carrinho: carrinho,
     fornecedorId: carrinho.isNotEmpty ? carrinho.first.fornecedorId: "",

     ),
    PerfilPage(usuario: widget.usuario),
  ];
}
@override 
void dispose() {
  _focusNode.dispose();
  _scrollController.dispose();
}

void _voltarLogin(BuildContext context){
  Navigator.of(context).pushNamedAndRemoveUntil(
  '/login',
    (route) =>false
  );
}

// mosttar imagem em tamanho real 
void _mostrarImagemEmTamanhoReal(BuildContext context, String imagePath, String productName) {
  showDialog(
    context: context, 
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: const EdgeInsets.all(0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        content: Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Hero(
                      tag: imagePath, 
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
            //Botão Fechar 
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                   icon: const Icon(Icons.close, color: Colors.white),
                   onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }
// Adicionar ao Carrinho 
void _mostrarDetalhesProduto(BuildContext context, Map<String, dynamic> produto) {
  showDialog(
    context: context, 
    builder: (context) {
      return AlertDialog(
        shape:  RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(produto['name'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold )),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                produto['image'],
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            if (produto['descricao'] !=null)
            Text(produto['descricao'], textAlign: TextAlign.center),
            const SizedBox(height:10),
            if (produto['preco'] !=null)
            Text(
              "R\$${(produto['preco'] as double).toStringAsFixed(2)}",
             style: const 
             TextStyle(color: Colors.redAccent, 
             fontWeight: FontWeight.bold),
              
              ),  
            ],
          ),
          actions: [
            TextButton(
              onPressed: ()=> Navigator.pop(context),
               child: const Text("Cancelar"),
               ),
               ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

                ),
                onPressed: () {
                  setState(() {
                    carrinho.add(Produto(
                      nome: produto['name'],
                       descricao: produto['descricao'], 
                       preco: produto['preco'],
                       imagePath: produto['image'],
                       fornecedorId: produto['fornecedorId']
                       ));
                  });
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${produto['name']} adicionado ao carrinho"),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    )
                  );
                 
               }, 
               icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
               label: const Text("Adicionar", style: TextStyle(color: Colors.white))
              )
           ],
          );
        }  
      );
    }
Widget buildsection(
  BuildContext context,
  String title, 
  List<Map<String, dynamic>> items){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
        ),
        const SizedBox(height:10),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 180/220,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final produto = items[index];
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                        offset: const Offset(0, 3)
                      )
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Hero(
                        tag: produto['image'],
                        child: GestureDetector(                   
                        onTap: () {
                          _mostrarImagemEmTamanhoReal(
                            context,produto['image'], produto ['name']);

                        },
                     child:  ClipRRect(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(16),
                        ),
                        child: Image.asset(produto['image'],
                         fit: BoxFit.cover,
                         width: 180,
                         height: 110,
                        ),
                      ),
                    )
                  ),
                      
                      const SizedBox(height: 8),
                      Text(
                        produto['name'],
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      if (produto['descricao'] != null)
                      Padding(
                        padding:const EdgeInsets.symmetric(horizontal:8),
                        child: Text(
                          produto['descricao'],
                          textAlign:TextAlign.center,
                          style :GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (produto['preco'] != null)
                      Text(
                        "R\$ ${(produto['preco'] as double).toStringAsFixed(2)}",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)
                          )
                        ),
                        onPressed: () => _mostrarDetalhesProduto(context, produto),
                        icon: const Icon(Icons.add_shopping_cart, color: Colors.white), 
                        label: const Text(
                          "Adicionar",
                          style: TextStyle(color: Colors.white),
                        ))
                      ],
                    )
                  )
                );
             }
            )
      ]);
      
    }

    Widget _buildDestaqueCard({
      required String imagePath,
      required String title,
      required double preco,
      required String descricao,
    })    {
      return Container(
        width: 180,
        margin: const EdgeInsets.only(left: 16, right: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius:8,
            offset: Offset(0, 4))
          ]
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _mostrarImagemEmTamanhoReal(context, imagePath, title),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.asset(imagePath, height: 130, width: double.infinity,
                ),
              ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    descricao,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                Text(
                  "R\$${preco.toStringAsFixed(2)}",
                  style:  GoogleFonts.poppins(fontSize: 15, color:Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
              ]
            ),
          ),
        );
      }

@override 
Widget build(BuildContext context) {
  // Lista de doces
  final List<Map<String, dynamic>> doces = [
    {"name": "Pão doce",
    "descricao": "Pão fofinho com coco ralado",
    "preco": 13.50,
    "image": "assets/imagens/pao_doce.jpeg",
    "fornecedorId": "FORNECEDOR_PADRAO",


    },

    {"name": "Pão dode de nutela",
    "descricao": "Pão recheado com nutela",
    "preco":25.00,
    "image": "assets/imagens/pao_doce_nutela.jpg",
    },
    {"name": "Bolo de cenoura",
    "descricao": "Fatia de bolo de cenoura com cobertura de chocolate",
    "preco": 9.90,
    "image": "assets/imagens/fatia_de_bolo_cenoura.jpg",
    "fornecedorId": "FORNECEDOR_PADRAO",


    },
    {
      "name": "Donnet com cobertura de chocolate",
      "descricao": "Massa fofinha com brigdeiro de chocolate belga",
      "preco": 14.00,
      "image": "assets/imagens/donnet_cobertura_brigadeiro.jpg",
    },
    {
    "name": "Torta de Limão",
    "descricao": "Uma base crocrante de biscoitos abraçam o recheio cremoso ",
    "preco": 24.99,
    "image": "assets/imagens/torta_limao.jpg",
    "fornecedorId": "FORNECEDOR_PADRAO",


    },
    {
      "name": "Bolinhos de chuva",
      "descricao": "Deliciosos bolinhos com gostinho de comida de casa",
      "preco": 3.50,
      "image": "assets/imagens/bolinho.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Bolinho Sonho",
      "descricao": "Sonho dos deuses: Prepare-se para morder uma nuvem",
      "preco": 3.50,
      "image": "assets/imagens/sonho.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    }
  ];
  final List<Map<String, dynamic>> salgados = [
    {"name": "Pão salgado de calabresa",
    "descricao": "Pão recheado com calabresa",
    "preco": 15.00,
    "image": "assets/imagens/pao_salgado_calabresa.jpg",
    "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Espaguete fresco",
      "descricao": "Espaguete artesanal, ideal para seu molho favorito",
      "preco": 12.50,
      "image": "assets/imagens/espaguete_fresco.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {"name": "Joelho de presunto e queijo",
    "descricao": "Delicioso salgado assado, recheado com fatias generosas de presunto e queijo mussarela ",
    "preco": 8.00,
    "image": "assets/imagens/joelho_presunto_queijo.jpg",
    "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Esfirra de carne Moida",
      "descricao": "Carne moida temperada, co ceboa e tomates triturados",
      "preco": 4.00,
      "image": "assets/imagens/esfirra_carne_moida.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Pãozinho de frios",
      "descricao": "Pequenas tentações em pão de forma recheadas com uma seleção de frios de alta qualidade",
      "preco": 7.50,
      "image": "assets/imagens/pao_frios.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Joelho de frango",
      "descricao": "Salgado assado com generoso recheio de frango com catupiry",
      "preco": 9.90,
      "image": "assets/imagens/joelho_frango.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Bolinha de queijo",
      "descricao": "bolinhas de queijo com massa leve e recheio generoso",
      "preco": 2.00,
      "image": "assets/imagens/bolinho_queijo.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",


    },
    {
      "name": "Coxinha de frango",
      "descricao": "Coxinha premium de frango co requeijao cremoso e frango",
      "preco": 4.50,
      "image": "assets/imagens/coxinha.jpg",
    },
    {
      "name": "Risoles de carne",
      "descricao": "Risoles artesanal com carne moida",
      "preco": 4.50,
      "image": "assets/imagens/risoles.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Enroladinho de salsicha",
      "descricao": "enroladinho  artesanal",
      "preco": 4.50,
      "image": "assets/imagens/enroladinho.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    },
    {
      "name": "Pastel de carne",
      "descricao": "Carne moida suculenta, temperada com alho, cebola e especiarias",

      "preco": 4.50,
      "image": "assets/imagens/pastel.jpg",
      "fornecedorId": "FORNECEDOR_PADRAO",

    }
  ];
  
  return Scaffold(
    backgroundColor: const Color(0xFFF8F8F8),

    appBar: AppBar(
      title: Text('Massas Delivery', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      backgroundColor: Colors.redAccent,
    ),
    
   body: SingleChildScrollView(
    controller: _scrollController,
    child: Column(
      children: [
        Image.asset(
          "assets/imagens/topo.png",
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
        ),
        const SizedBox(height: 20),
        // Mensagem de boa vindas
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.redAccent.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ]
            ),
          

           child: Text(
             "Bem-Vindo ao Massas delivery!",
             style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent
             ),
           ),
          ),
        ),

        // Endereço e contato 
        if (widget.usuario.endereco != null || widget.usuario.telefone != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.redAccent.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Seus dados",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                    fontSize: 18
                  ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.usuario.endereco != null)
                  Text("Endereço: ${widget.usuario.endereco}",
                  style: GoogleFonts.poppins(fontSize: 14)
                  ),
                  if (widget.usuario.telefone != null)
                  Text("Contato: ${widget.usuario.telefone!}",
                  style: GoogleFonts.poppins(fontSize: 14))
                ],
              ),

              ),
            ),
           const SizedBox(height: 20),
           Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text( "Destaques da Semana",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              )
              ),
              TextButton(
                onPressed: () {},
                 child: Text(
                  "ver tudo",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                 ),
                ),
              ],
             
              ),
            ),
           
           const SizedBox(height: 10),
           SizedBox(
            height: 260,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildDestaqueCard(
                  imagePath: "assets/imagens/pao_doce_nutela.jpg",
                  title: "Pão doce com Nutella",
                  preco: 30.00,
                  descricao: "Macio, recheado com Nutella ",
                ),
                _buildDestaqueCard(
                  imagePath: "assets/imagens/pao_salgado_calabresa.jpg",
                  title: "Pão recheado com calabresa",
                  preco: 32.00,
                  descricao: "Recheio suculento e massa macia"
                )  
              ],
            ),
          ),
                  
              

           // Banner promocional
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: const DecorationImage(
                image: AssetImage("assets/imagens/banner_promo.png",
                ),
                fit: BoxFit.cover,
                 )
            ),
          ),
                const SizedBox(height: 25),

           // Seção
           buildsection(context,"Doces",doces),
           buildsection(context,"Salgados", salgados),
           const SizedBox(height: 40),
          
      ]
    )
  ),
   bottomNavigationBar: BottomNavigationBar(
    currentIndex: _currentIndex,
    selectedItemColor: Colors.redAccent,
    unselectedItemColor: Colors.grey,
    items: const  [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
      BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Carrinho"),
      BottomNavigationBarItem(icon:Icon( Icons.person), label:"Perfil")
    ],
    onTap: (index) {
      setState(() {
        _currentIndex = index;
      });
      if(index == 0 ) {
        _scrollController.animateTo(0.0, 
        duration: const Duration(milliseconds: 300), 
        curve: Curves.easeOut,
        );
      }

      // meus pedidos
     
      else if (index == 1) {
      Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CarrinhoPage(
        usuarioId: widget.usuario.id,
        carrinho: carrinho,
        fornecedorId: carrinho.isNotEmpty ? carrinho.first.fornecedorId : "",

        ))
       );
      // Perfil
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PerfilPage(usuario: widget.usuario)),
      );
    } else if (index== 0) {
      _scrollController.animateTo(0.0,
      duration: const Duration(milliseconds: 300), 
      curve: Curves.easeOut,
      );
    }
  }
)
);
  
}
}
