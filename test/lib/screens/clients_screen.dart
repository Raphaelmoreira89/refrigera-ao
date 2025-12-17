import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class ClientsScreen extends StatefulWidget {
  final bool readOnly; // Novo parâmetro para controlar permissões
  
  const ClientsScreen({super.key, this.readOnly = false});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cpfController = TextEditingController();

  void _addClient() {
    if (_nameController.text.isNotEmpty && _phoneController.text.isNotEmpty) {
      setState(() {
        MockData.clients.add(Client(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text.isEmpty ? null : _addressController.text,
          cpf: _cpfController.text.isEmpty ? null : _cpfController.text,
        ));
      });
      
      _nameController.clear();
      _phoneController.clear();
      _addressController.clear();
      _cpfController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cliente cadastrado com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome e Telefone são obrigatórios.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cpfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestão de Clientes')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- ÁREA DE CADASTRO FIXA ---
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Novo Cliente',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nome Completo *', prefixIcon: Icon(Icons.person), border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Telefone *', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder(), isDense: true),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'Endereço (Opcional)', prefixIcon: Icon(Icons.home), border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _cpfController,
                      decoration: const InputDecoration(labelText: 'CPF (Opcional)', prefixIcon: Icon(Icons.badge), border: OutlineInputBorder(), isDense: true),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addClient,
                        icon: const Icon(Icons.person_add),
                        label: const Text('CADASTRAR CLIENTE'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('Clientes Cadastrados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // --- LISTA DE CLIENTES ---
            MockData.clients.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Nenhum cliente cadastrado.')))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: MockData.clients.length,
                    itemBuilder: (context, index) {
                      final client = MockData.clients[index];
                      
                      final clientServices = MockData.services.where((s) => s.clientId == client.id).toList();
                      final clientSales = MockData.sales.where((s) => s.clientId == client.id).toList();

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(client.name[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          title: Text(client.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${client.phone}\n${client.address ?? "Sem endereço"}'),
                          // Se NÃO for readOnly, mostra o botão de excluir no trailing (padrão antigo ou novo botão)
                          // Se FOR readOnly, não mostra nada
                          trailing: widget.readOnly 
                              ? null 
                              : IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      MockData.clients.removeAt(index);
                                    });
                                  },
                                ),
                          childrenPadding: const EdgeInsets.all(16),
                          children: [
                            if (clientServices.isEmpty && clientSales.isEmpty)
                              const Text('Nenhum histórico encontrado.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                            
                            if (clientServices.isNotEmpty) ...[
                              const Align(alignment: Alignment.centerLeft, child: Text('Serviços:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange))),
                              const SizedBox(height: 4),
                              ...clientServices.map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 4, left: 8),
                                child: Text('• ${s.serviceDescription} (${s.date.day}/${s.date.month}) - R\$ ${s.value}'),
                              )),
                              const SizedBox(height: 8),
                            ],

                            if (clientSales.isNotEmpty) ...[
                              const Align(alignment: Alignment.centerLeft, child: Text('Compras:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                              const SizedBox(height: 4),
                              ...clientSales.map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 4, left: 8),
                                child: Text('• ${s.productName} (${s.date.day}/${s.date.month}) - R\$ ${s.totalValue}'),
                              )),
                            ],
                          ],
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
