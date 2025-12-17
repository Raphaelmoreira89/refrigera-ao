import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class TechnicianHistoryScreen extends StatelessWidget {
  final String technicianName;

  const TechnicianHistoryScreen({super.key, required this.technicianName});

  void _shareServiceRecord(BuildContext context, ServiceRecord service, String method) {
    // Simulação do envio
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Enviando comprovante de "${service.serviceDescription}" via $method...'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showShareOptions(BuildContext context, ServiceRecord service) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Enviar por E-mail'),
                subtitle: const Text('cliente@email.com'), // Simulado
                onTap: () {
                  Navigator.pop(context);
                  _shareServiceRecord(context, service, 'E-mail');
                },
              ),
              ListTile(
                leading: const Icon(Icons.message, color: Colors.green),
                title: const Text('Enviar por WhatsApp'),
                subtitle: const Text('(11) 99999-9999'), // Simulado
                onTap: () {
                  Navigator.pop(context);
                  _shareServiceRecord(context, service, 'WhatsApp');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filtrar serviços realizados por este técnico (Histórico)
    final history = MockData.services.where((s) => s.technicianName == technicianName).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de Atendimentos')),
      body: history.isEmpty
          ? const Center(child: Text('Nenhum atendimento realizado.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final service = history[index];
                // Formatação simples da data
                final dateStr = '${service.date.day.toString().padLeft(2, '0')}/${service.date.month.toString().padLeft(2, '0')}/${service.date.year} às ${service.date.hour}:${service.date.minute}';

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueGrey.shade100,
                      child: const Icon(Icons.check, color: Colors.blueGrey),
                    ),
                    title: Text(service.serviceDescription, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Data: $dateStr'),
                        Text('Valor: R\$ ${service.value.toStringAsFixed(2)}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.share, color: Colors.blue),
                      tooltip: 'Enviar Cópia para Cliente',
                      onPressed: () => _showShareOptions(context, service),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
