import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import 'clients_screen.dart';
import 'suppliers_screen.dart';
import 'inventory_screen.dart' hide Product; // Escondendo Product de inventory_screen para evitar conflito
import 'sales_screen.dart'; // Importando a nova tela de vendas
import '../data/mock_data.dart'; // Usando Product daqui

class SalesDashboard extends StatefulWidget {
  const SalesDashboard({super.key});

  @override
  State<SalesDashboard> createState() => _SalesDashboardState();
}

class _SalesDashboardState extends State<SalesDashboard> {
  String? _scannedProduct;

  // Simula a leitura de um código de barras
  void _simulateBarcodeScan() {
    // Aqui você integraria uma lib como flutter_barcode_scanner
    // Vamos simular que leu o código '789123456' (Gás R410A)
    const scannedCode = '789123456'; 
    
    final product = MockData.products.firstWhere(
      (p) => p.barcode == scannedCode,
      orElse: () => Product(name: 'Produto não encontrado', barcode: '', quantity: 0, costPrice: 0, salePrice: 0),
    );

    setState(() {
      if (product.barcode.isNotEmpty) {
        _scannedProduct = 'Produto: ${product.name}\nPreço: R\$ ${product.salePrice.toStringAsFixed(2)}\nEstoque: ${product.quantity}';
      } else {
        _scannedProduct = 'Código $scannedCode não encontrado.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Estende o corpo atrás da AppBar para o gradiente
      appBar: AppBar(
        title: const Text(
          'Painel do Vendedor',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1565C0), // Azul Médio
              Color(0xFF0D47A1), // Azul Escuro
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // --- ÁREA DE LEITURA DE CÓDIGO DE BARRAS ---
                Card(
                  elevation: 8,
                  color: Colors.white,
                  shadowColor: Colors.black45,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Leitor de Código de Barras',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1565C0)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.qr_code_scanner, size: 30, color: Color(0xFF1565C0)),
                              onPressed: _simulateBarcodeScan,
                              tooltip: 'Simular Leitura',
                            ),
                          ],
                        ),
                        if (_scannedProduct != null) ...[
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            _scannedProduct!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // --- GRID DE OPÇÕES ---
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4, // AJUSTADO PARA 4 COLUNAS
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.9, // AJUSTADO PARA MOBILE
                  children: [
                    DashboardCard(
                      title: 'Estoque',
                      icon: Icons.inventory,
                      color: Colors.blue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const InventoryScreen()),
                        );
                      },
                    ),
                    DashboardCard(
                      title: 'Catálogo',
                      icon: Icons.list_alt,
                      color: Colors.indigo,
                      onTap: () {
                        // Abre a tela de estoque com cadastro conforme solicitado
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const InventoryScreen()),
                        );
                      },
                    ),
                    DashboardCard(
                      title: 'Nova Venda',
                      icon: Icons.point_of_sale,
                      color: Colors.teal,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SalesScreen()),
                        );
                      },
                    ),
                    DashboardCard(
                      title: 'Clientes',
                      icon: Icons.person_pin,
                      color: Colors.indigo,
                      onTap: () {
                        // Passando argumento para bloquear exclusão (ReadOnly)
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ClientsScreen(readOnly: true)),
                        );
                      },
                    ),
                    DashboardCard(
                      title: 'Fornecedores',
                      icon: Icons.local_shipping,
                      color: Colors.blueGrey,
                      onTap: () {
                        // Passando argumento para bloquear exclusão (ReadOnly)
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SuppliersScreen(readOnly: true)),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
