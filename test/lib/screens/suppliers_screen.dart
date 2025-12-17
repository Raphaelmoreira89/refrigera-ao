import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class SuppliersScreen extends StatefulWidget {
  final bool readOnly; // Novo parâmetro

  const SuppliersScreen({super.key, this.readOnly = false});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _addressController = TextEditingController();

  void _addSupplier() {
    if (_nameController.text.isNotEmpty && 
        _phoneController.text.isNotEmpty && 
        _cnpjController.text.isNotEmpty) {
      
      setState(() {
        MockData.suppliers.add(Supplier(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          phone: _phoneController.text,
          cnpj: _cnpjController.text,
          address: _addressController.text.isEmpty ? null : _addressController.text,
        ));
      });
      
      _nameController.clear();
      _phoneController.clear();
      _cnpjController.clear();
      _addressController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fornecedor cadastrado com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome, Telefone e CNPJ são obrigatórios.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cnpjController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestão de Fornecedores')),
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
                      'Novo Fornecedor',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Razão Social / Nome *', prefixIcon: Icon(Icons.business), border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cnpjController,
                            decoration: const InputDecoration(labelText: 'CNPJ *', prefixIcon: Icon(Icons.badge), border: OutlineInputBorder(), isDense: true),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            decoration: const InputDecoration(labelText: 'Telefone *', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder(), isDense: true),
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'Endereço (Opcional)', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder(), isDense: true),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addSupplier,
                        icon: const Icon(Icons.add_business),
                        label: const Text('CADASTRAR FORNECEDOR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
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
            const Text('Fornecedores Cadastrados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // --- LISTA DE FORNECEDORES ---
            MockData.suppliers.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Nenhum fornecedor cadastrado.')))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: MockData.suppliers.length,
                    itemBuilder: (context, index) {
                      final supplier = MockData.suppliers[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueGrey.shade100,
                            child: const Icon(Icons.local_shipping, color: Colors.blueGrey),
                          ),
                          title: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CNPJ: ${supplier.cnpj}'),
                              Text('Tel: ${supplier.phone}'),
                              if (supplier.address != null) Text(supplier.address!),
                            ],
                          ),
                          isThreeLine: true,
                          // Se for readOnly, esconde o botão de excluir
                          trailing: widget.readOnly 
                              ? null 
                              : IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      MockData.suppliers.removeAt(index);
                                    });
                                  },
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
