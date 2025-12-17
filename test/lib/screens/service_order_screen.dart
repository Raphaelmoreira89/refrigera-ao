import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class ServiceOrderScreen extends StatefulWidget {
  const ServiceOrderScreen({super.key});

  @override
  State<ServiceOrderScreen> createState() => _ServiceOrderScreenState();
}

class _ServiceOrderScreenState extends State<ServiceOrderScreen> {
  // Controllers
  final _clientNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _priority = 'Média';
  String? _selectedTechnician;

  // Obtendo técnicos do MockData
  List<String> get _technicians => MockData.employees
      .where((e) => e.role == 'Técnico')
      .map((e) => e.name)
      .toList();

  @override
  void dispose() {
    _clientNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveOrder() {
    if (_clientNameController.text.isNotEmpty && 
        _titleController.text.isNotEmpty && 
        _selectedTechnician != null) {
      
      final newOrder = ServiceOrder(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        clientName: _clientNameController.text,
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        technician: _selectedTechnician!,
        createdAt: DateTime.now(),
      );

      setState(() {
        MockData.serviceOrders.add(newOrder);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Chamado criado para ${_clientNameController.text}!\nTécnico: $_selectedTechnician'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context); // Retorna ao dashboard
    } else {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha os campos obrigatórios e selecione um técnico.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Chamado')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dados do Cliente',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _clientNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Cliente *', 
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefone', 
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Endereço', 
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detalhes do Serviço',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título do Chamado *', 
                        hintText: 'Ex: Ar condicionado não gela',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição do Problema', 
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _priority,
                            decoration: const InputDecoration(labelText: 'Prioridade', border: OutlineInputBorder(), isDense: true),
                            items: const [
                              DropdownMenuItem(value: 'Baixa', child: Text('Baixa', style: TextStyle(color: Colors.green))),
                              DropdownMenuItem(value: 'Média', child: Text('Média', style: TextStyle(color: Colors.orange))),
                              DropdownMenuItem(value: 'Alta', child: Text('Alta', style: TextStyle(color: Colors.red))),
                            ],
                            onChanged: (val) => setState(() => _priority = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedTechnician,
                            decoration: const InputDecoration(labelText: 'Técnico *', border: OutlineInputBorder(), isDense: true),
                            items: _technicians.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (val) => setState(() => _selectedTechnician = val),
                            hint: const Text('Selecione'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _saveOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.save),
                        label: const Text('ABRIR CHAMADO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
