import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/mock_data.dart';

// Classe auxiliar para o Carrinho
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.salePrice * quantity;
}

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  // Dados da Venda
  final List<CartItem> _cart = [];
  
  // Controllers do Cliente/Estabelecimento
  final _clientNameController = TextEditingController();
  final _clientCpfController = TextEditingController();
  final _establishmentNameController = TextEditingController(text: 'Refrigeração Tech Ltda');
  final _establishmentAddressController = TextEditingController(text: 'Av. Principal, 1000 - Centro');

  double get _totalSaleValue => _cart.fold(0, (sum, item) => sum + item.total);

  void _addToCart(Product product) {
    final existingIndex = _cart.indexWhere((item) => item.product.barcode == product.barcode);
    
    setState(() {
      if (existingIndex >= 0) {
        // Se já existe, aumenta quantidade se tiver estoque
        if (_cart[existingIndex].quantity < product.quantity) {
          _cart[existingIndex].quantity++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estoque máximo atingido para este item.')));
        }
      } else {
        // Se não existe, adiciona
        if (product.quantity > 0) {
          _cart.add(CartItem(product: product));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produto sem estoque!')));
        }
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() {
      _cart.removeAt(index);
    });
  }

  void _updateQuantity(int index, int delta) {
    setState(() {
      final item = _cart[index];
      final newQty = item.quantity + delta;
      
      if (newQty > 0 && newQty <= item.product.quantity) {
        item.quantity = newQty;
      }
    });
  }

  // Finalizar Venda e Atualizar MockData
  void _finishSale() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Carrinho vazio!')));
      return;
    }

    if (_clientNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o nome do cliente.')));
      return;
    }

    // Processar cada item do carrinho
    for (var item in _cart) {
      // 1. Criar registro de venda
      final saleRecord = SalesRecord(
        DateTime.now().millisecondsSinceEpoch.toString(),
        'Vendedor Atual', // Em um app real, viria do login
        item.product.name,
        item.quantity,
        item.total,
        DateTime.now(),
        clientId: _clientNameController.text, // Usando o campo clientId para guardar o nome provisoriamente
      );

      MockData.sales.add(saleRecord);

      // 2. Baixar estoque (Encontrar o produto original na lista estática e atualizar)
      final productInStock = MockData.products.firstWhere((p) => p.barcode == item.product.barcode);
      productInStock.quantity -= item.quantity;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Venda realizada com sucesso!')));
    Navigator.pop(context);
  }

  // Gerar e Imprimir Nota
  Future<void> _printInvoice() async {
    if (_cart.isEmpty) return;

    final pdf = pw.Document();
    final date = DateTime.now();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, // Formato Cupom Fiscal
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: pw.Text(_establishmentNameController.text, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
              pw.Center(child: pw.Text(_establishmentAddressController.text, style: const pw.TextStyle(fontSize: 8))),
              pw.Divider(),
              pw.Text('NOTA DE VENDA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
              pw.Text('Data: ${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('Cliente: ${_clientNameController.text}', style: const pw.TextStyle(fontSize: 8)),
              if (_clientCpfController.text.isNotEmpty)
                pw.Text('CPF: ${_clientCpfController.text}', style: const pw.TextStyle(fontSize: 8)),
              
              pw.Divider(),
              
              // Itens
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Qtd x Item', style: const pw.TextStyle(fontSize: 8)),
                  pw.Text('Total', style: const pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 4),
              ..._cart.map((item) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(item.product.name, style: const pw.TextStyle(fontSize: 8)),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('${item.quantity} x R\$ ${item.product.salePrice.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
                        pw.Text('R\$ ${item.total.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                    pw.SizedBox(height: 2),
                  ]
                );
              }),
              
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL A PAGAR:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  pw.Text('R\$ ${_totalSaleValue.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                ],
              ),
              
              pw.SizedBox(height: 20),
              pw.Center(child: pw.Text('Obrigado pela preferência!', style: const pw.TextStyle(fontSize: 8))),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Venda')),
      body: Column(
        children: [
          // 1. Cabeçalho (Estabelecimento e Cliente)
          ExpansionTile(
            title: const Text('Dados da Venda', style: TextStyle(fontWeight: FontWeight.bold)),
            initiallyExpanded: true,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _establishmentNameController,
                      decoration: const InputDecoration(labelText: 'Estabelecimento', isDense: true, border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _clientNameController,
                            decoration: const InputDecoration(labelText: 'Nome do Cliente', isDense: true, border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _clientCpfController,
                            decoration: const InputDecoration(labelText: 'CPF/CNPJ', isDense: true, border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(),

          // 2. Busca de Produtos
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Autocomplete<Product>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text == '') {
                  return const Iterable<Product>.empty();
                }
                return MockData.products.where((Product option) {
                  return option.name.toLowerCase().contains(textEditingValue.text.toLowerCase()) ||
                         option.barcode.contains(textEditingValue.text);
                });
              },
              displayStringForOption: (Product option) => '${option.name} (R\$ ${option.salePrice})',
              onSelected: (Product selection) {
                _addToCart(selection);
              },
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Buscar Produto (Nome ou Código)',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                );
              },
            ),
          ),

          // 3. Lista de Itens (Carrinho)
          Expanded(
            child: _cart.isEmpty
              ? const Center(child: Text('Carrinho vazio. Adicione produtos.'))
              : ListView.builder(
                  itemCount: _cart.length,
                  itemBuilder: (context, index) {
                    final item = _cart[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(item.product.name),
                        subtitle: Text('Unit: R\$ ${item.product.salePrice.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _updateQuantity(index, -1),
                              color: Colors.red,
                            ),
                            Text('${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _updateQuantity(index, 1),
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Text('R\$ ${item.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.grey),
                              onPressed: () => _removeFromCart(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),

          // 4. Rodapé (Total e Ações)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('R\$ ${_totalSaleValue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _printInvoice,
                        icon: const Icon(Icons.print),
                        label: const Text('IMPRIMIR NOTA'),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _finishSale,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('FECHAR VENDA'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
