import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import 'employee_management_screen.dart';
import 'inventory_screen.dart';
import 'financial_screen.dart';
import 'service_order_screen.dart';
import 'clients_screen.dart';
import 'suppliers_screen.dart';
import 'alerts_screen.dart';
import '../data/mock_data.dart'; // Importando dados compartilhados

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // Totais fictícios para exemplo - idealmente viriam de um Provider ou Banco de Dados
    int totalEmployees = 2; 
    int totalProducts = 3;
    
    // Obtendo receita total
    double totalRevenue = MockData.getTotalRevenue();

    // Verificando alertas para colocar badge ou indicar status
    int lowStockCount = MockData.products.where((p) => p.quantity < 5).length;
    int delayedOrdersCount = MockData.serviceOrders.where((order) {
      final daysOpen = DateTime.now().difference(order.createdAt).inDays;
      return order.status != 'Concluído' && daysOpen > 7;
    }).length;
    int totalAlerts = lowStockCount + delayedOrdersCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Painel do Administrador')),
      body: SingleChildScrollView( // Usando SingleChild para permitir que Grid se ajuste se necessário
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Card de Entrada (Faturamento Total)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.green[700],
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Entrada Total',
                            style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'R\$ ${totalRevenue.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.trending_up, color: Colors.white, size: 32),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              GridView.count(
                shrinkWrap: true, // Importante para usar dentro de Column/SingleChild
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4, // Retornado para 4 colunas, ideal para mobile
                crossAxisSpacing: 8, // Espaçamento
                mainAxisSpacing: 8,
                childAspectRatio: 0.9, // Proporção ajustada para melhor visualização
                children: [
                  DashboardCard(
                    title: 'Equipe',
                    subtitle: '$totalEmployees Cadastrados',
                    icon: Icons.people,
                    color: Colors.purple,
                    onTap: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EmployeeManagementScreen()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Estoque',
                    subtitle: '$totalProducts Itens',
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
                    title: 'Financeiro',
                    icon: Icons.attach_money,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FinancialScreen()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Chamados',
                    icon: Icons.add_task,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ServiceOrderScreen()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Clientes',
                    icon: Icons.person_pin,
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClientsScreen()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Fornecedores',
                    icon: Icons.local_shipping,
                    color: Colors.blueGrey,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SuppliersScreen()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Atenção',
                    subtitle: totalAlerts > 0 ? '$totalAlerts Alertas' : 'Tudo Certo',
                    icon: Icons.warning_amber_rounded,
                    color: Colors.redAccent,
                    onTap: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AlertsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
