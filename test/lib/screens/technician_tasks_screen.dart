import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'service_execution_screen.dart';

class TechnicianTasksScreen extends StatelessWidget {
  final String technicianName;

  const TechnicianTasksScreen({super.key, required this.technicianName});

  @override
  Widget build(BuildContext context) {
    // Filtrar chamados para este técnico
    final myTasks = MockData.serviceOrders.where((order) {
      return order.technician == technicianName && order.status != 'Concluído';
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Meus Chamados')),
      body: myTasks.isEmpty
          ? const Center(child: Text('Nenhum chamado pendente para você.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myTasks.length,
              itemBuilder: (context, index) {
                final task = myTasks[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getPriorityColor(task.priority),
                      child: const Icon(Icons.assignment, color: Colors.white),
                    ),
                    title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cliente: ${task.clientName}'),
                        Text('Prioridade: ${task.priority}', style: TextStyle(color: _getPriorityColor(task.priority), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ServiceExecutionScreen(serviceOrder: task),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Alta': return Colors.red;
      case 'Média': return Colors.orange;
      default: return Colors.green;
    }
  }
}
