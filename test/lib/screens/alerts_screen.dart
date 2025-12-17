import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Filtrar dados que precisam de atenção
    final lowStockProducts = MockData.products.where((p) => p.quantity < 5).toList();
    
    final delayedOrders = MockData.serviceOrders.where((order) {
      final daysOpen = DateTime.now().difference(order.createdAt).inDays;
      return order.status != 'Concluído' && daysOpen > 7;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Itens com Atenção')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- ESTOQUE BAIXO ---
            _SectionHeader(
              title: 'Estoque Baixo (< 5 un)', 
              icon: Icons.production_quantity_limits, 
              color: Colors.red,
              count: lowStockProducts.length,
            ),
            const SizedBox(height: 8),
            if (lowStockProducts.isEmpty)
              const _EmptyState(message: 'Nenhum produto com estoque crítico.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: lowStockProducts.length,
                itemBuilder: (context, index) {
                  final product = lowStockProducts[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.warning, color: Colors.white)),
                      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Código: ${product.barcode}'),
                      trailing: Text('${product.quantity} un', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  );
                },
              ),

            const SizedBox(height: 32),

            // --- CHAMADOS ATRASADOS ---
            _SectionHeader(
              title: 'Chamados Atrasados (> 7 dias)', 
              icon: Icons.timer_off, 
              color: Colors.orange,
              count: delayedOrders.length,
            ),
            const SizedBox(height: 8),
            if (delayedOrders.isEmpty)
              const _EmptyState(message: 'Todos os chamados estão em dia.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: delayedOrders.length,
                itemBuilder: (context, index) {
                  final order = delayedOrders[index];
                  final daysOpen = DateTime.now().difference(order.createdAt).inDays;
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.history, color: Colors.white)),
                      title: Text(order.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${order.clientName}\nTécnico: ${order.technician}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Aberto há', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text('$daysOpen dias', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final int count;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Text('$count', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Text(message, style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic)),
      ),
    );
  }
}
