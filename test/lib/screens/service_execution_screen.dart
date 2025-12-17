import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../data/mock_data.dart';

class ServiceExecutionScreen extends StatefulWidget {
  final ServiceOrder serviceOrder;

  const ServiceExecutionScreen({super.key, required this.serviceOrder});

  @override
  State<ServiceExecutionScreen> createState() => _ServiceExecutionScreenState();
}

class _ServiceExecutionScreenState extends State<ServiceExecutionScreen> {
  // Estado da Execução
  bool _isStarted = false;
  XFile? _initialPhoto;
  XFile? _finalPhoto;

  // Detalhes
  final _detailsController = TextEditingController();
  final _batteryCostController = TextEditingController();
  final _serviceValueController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Future<void> _takePhoto(bool isInitial) async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        if (isInitial) {
          _initialPhoto = photo;
        } else {
          _finalPhoto = photo;
        }
      });
    }
  }

  void _startService() {
    if (_initialPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tire uma foto inicial para começar o serviço.')),
      );
      return;
    }
    setState(() {
      _isStarted = true;
    });
  }

  void _finishService() {
    if (_finalPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tire uma foto final para concluir o serviço.')),
      );
      return;
    }

    if (_detailsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Descreva os detalhes do serviço realizado.')),
      );
      return;
    }

    // Calcula o valor total
    double laborValue = double.tryParse(_serviceValueController.text) ?? 0.0;
    double extraCost = double.tryParse(_batteryCostController.text) ?? 0.0;
    double totalValue = laborValue + extraCost;

    // Cria o registro do serviço concluído
    final newServiceRecord = ServiceRecord(
      DateTime.now().millisecondsSinceEpoch.toString(),
      widget.serviceOrder.technician,
      widget.serviceOrder.title,
      DateTime.now(),
      totalValue,
      clientId: widget.serviceOrder.clientName,
    );

    // Adiciona ao MockData
    MockData.services.add(newServiceRecord);

    // ATUALIZAÇÃO DO STATUS DO CHAMADO (Correção de erro de lógica)
    try {
      final orderInList = MockData.serviceOrders.firstWhere((o) => o.id == widget.serviceOrder.id);
      orderInList.status = 'Concluído';
    } catch (e) {
      // Caso não encontre (não deveria acontecer), apenas segue
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Serviço concluído e registrado no financeiro!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Executar Chamado #${widget.serviceOrder.id}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.serviceOrder.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Cliente: ${widget.serviceOrder.clientName}'),
                    Text('Descrição: ${widget.serviceOrder.description}'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(4)),
                      child: Text('Prioridade: ${widget.serviceOrder.priority}', style: TextStyle(color: Colors.orange[900])),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('1. Início do Atendimento', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildPhotoArea(
              label: 'Foto Inicial (Chegada/Estado Atual)',
              photo: _initialPhoto,
              onTap: () => _takePhoto(true),
              enabled: !_isStarted,
            ),
            if (!_isStarted) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _startService,
                icon: const Icon(Icons.play_arrow),
                label: const Text('INICIAR SERVIÇO'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
            if (_isStarted) ...[
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              const Text('2. Detalhes da Execução', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _detailsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descreva o que foi feito...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _serviceValueController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Valor Mão de Obra (R\$)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.handyman),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _batteryCostController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Custo Peças (R\$)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('3. Conclusão', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildPhotoArea(
                label: 'Foto Final (Serviço Concluído)',
                photo: _finalPhoto,
                onTap: () => _takePhoto(false),
                enabled: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _finishService,
                icon: const Icon(Icons.check_circle),
                label: const Text('FECHAR CHAMADO'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoArea({required String label, XFile? photo, required VoidCallback onTap, required bool enabled}) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: photo != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: kIsWeb
                    ? Image.network(
                        photo.path,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : Image.file(
                        File(photo.path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 40, color: Colors.grey[600]),
                  const SizedBox(height: 8),
                  Text(label, style: TextStyle(color: Colors.grey[600])),
                ],
              ),
      ),
    );
  }
}
