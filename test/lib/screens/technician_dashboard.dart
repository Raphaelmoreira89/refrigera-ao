import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import 'technician_tasks_screen.dart';
import 'technician_history_screen.dart'; // Nova importação

class TechnicianDashboard extends StatelessWidget {
  const TechnicianDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Estende o corpo atrás da AppBar para o gradiente
      appBar: AppBar(
        title: const Text(
          'Painel do Técnico',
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Grid com cards reduzidos (mesmo tamanho do Vendedor/Admin)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4, // AJUSTADO PARA 4 COLUNAS
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.9, // AJUSTADO PARA MOBILE
                  children: [
                    DashboardCard(
                      title: 'Meus Chamados',
                      icon: Icons.assignment,
                      color: Colors.deepOrange,
                      onTap: () {
                         // Navega para a lista de tarefas do técnico (Simulando o técnico "Carlos Silva")
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TechnicianTasksScreen(technicianName: 'Carlos Silva'),
                          ),
                        );
                      },
                    ),
                    DashboardCard(
                       title: 'Histórico',
                       icon: Icons.history,
                       color: Colors.blueGrey,
                       onTap: () {
                         // Navega para o histórico (Simulando o técnico "Carlos Silva")
                         Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TechnicianHistoryScreen(technicianName: 'Carlos Silva'),
                          ),
                        );
                       },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Chamados Recentes:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                // Exemplo de lista de chamados fictícia
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child: const Icon(Icons.warning, color: Colors.red),
                    ),
                    title: const Text('Conserto Ar Condicionado - Cliente A', style: TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: const Text('Rua das Flores, 123 - Urgente'),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.withOpacity(0.1),
                      child: const Icon(Icons.build, color: Colors.blue),
                    ),
                    title: const Text('Manutenção Preventiva - Cliente B', style: TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: const Text('Av. Principal, 500'),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
