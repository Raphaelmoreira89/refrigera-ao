import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/mock_data.dart'; // Importando dados compartilhados
import 'package:intl/intl.dart'; // Para formatação de data

class FinancialScreen extends StatefulWidget {
  const FinancialScreen({super.key});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> {
  // Controle de Data (Mês/Ano atual por padrão)
  DateTime _selectedDate = DateTime.now();
  
  // Controllers para nova despesa
  final _expenseDescController = TextEditingController();
  final _expenseValueController = TextEditingController();
  String _expenseCategory = 'Fixo';
  DateTime? _expenseDueDate;
  DateTime? _expensePaymentDate;

  // Getters para filtrar os dados baseados no mês selecionado
  List<ServiceRecord> get _filteredServices {
    return MockData.services.where((s) {
      return s.date.month == _selectedDate.month && s.date.year == _selectedDate.year;
    }).toList();
  }

  List<SalesRecord> get _filteredSales {
    return MockData.sales.where((s) {
      return s.date.month == _selectedDate.month && s.date.year == _selectedDate.year;
    }).toList();
  }

  List<ExpenseRecord> get _filteredExpenses {
    return MockData.expenses.where((e) {
      // Mostra despesas com vencimento no mês selecionado
      return e.dueDate.month == _selectedDate.month && e.dueDate.year == _selectedDate.year;
    }).toList();
  }

  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
  }

  void _addExpense() {
    if (_expenseDescController.text.isNotEmpty && _expenseValueController.text.isNotEmpty && _expenseDueDate != null) {
      final value = double.tryParse(_expenseValueController.text);
      if (value != null) {
        setState(() {
          MockData.expenses.add(ExpenseRecord(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            description: _expenseDescController.text,
            value: value,
            dueDate: _expenseDueDate!,
            paymentDate: _expensePaymentDate,
            category: _expenseCategory,
          ));
        });
        _expenseDescController.clear();
        _expenseValueController.clear();
        _expenseDueDate = null;
        _expensePaymentDate = null;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Despesa salva!'), backgroundColor: Colors.green,));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha Descrição, Valor e Vencimento.'), backgroundColor: Colors.red,));
    }
  }

  Future<void> _selectDate(BuildContext context, bool isDueDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020), 
        lastDate: DateTime(2030)
    );
    if (picked != null) {
        setState(() {
          if(isDueDate) {
            _expenseDueDate = picked;
          } else {
            _expensePaymentDate = picked;
          }
        });
    }
  }

  // Função para gerar PDF (Adaptada para usar dados filtrados)
  Future<void> generateFinancialReportPdf() async {
    final pdf = pw.Document();
    
    final services = _filteredServices;
    final sales = _filteredSales;
    final expenses = _filteredExpenses;

    double totalServiceRevenue = services.fold(0, (sum, item) => sum + item.value);
    double totalSalesRevenue = sales.fold(0, (sum, item) => sum + item.totalValue);
    double totalExpenses = expenses.fold(0, (sum, item) => sum + item.value);
    
    double totalRevenue = totalServiceRevenue + totalSalesRevenue;
    double netProfit = totalRevenue - totalExpenses;
    
    final monthName = '${_selectedDate.month}/${_selectedDate.year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text('Relatório Financeiro - $monthName', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            ),
            
            pw.SizedBox(height: 20),
            
            // Resumo Geral
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(), borderRadius: pw.BorderRadius.circular(8)),
              padding: const pw.EdgeInsets.all(10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('BALANÇO MENSAL', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Receita Total:'),
                      pw.Text('R\$ ${totalRevenue.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.green)),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Despesas Totais:'),
                      pw.Text('- R\$ ${totalExpenses.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.red)),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('LUCRO LÍQUIDO:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text('R\$ ${netProfit.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: netProfit >= 0 ? PdfColors.blue : PdfColors.red)),
                    ],
                  ),
                ],
              ),
            ),
            
            pw.SizedBox(height: 30),
            
            // Lista de Despesas
            pw.Text('Detalhamento de Despesas', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            if (expenses.isEmpty)
              pw.Text('Nenhuma despesa registrada.')
            else
              pw.Table.fromTextArray(
                context: context,
                headers: ['Vencimento', 'Descrição', 'Status', 'Valor'],
                data: expenses.map((e) => [
                  DateFormat('dd/MM/yy').format(e.dueDate),
                  e.description,
                  e.paymentDate != null ? 'PAGO' : 'PENDENTE',
                  'R\$ ${e.value.toStringAsFixed(2)}',
                ]).toList(),
              ),

            pw.SizedBox(height: 30),
            
            // Lista de Serviços
            pw.Text('Detalhamento de Receitas (Serviços & Vendas)', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text('Consulte o app para detalhes linha a linha.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Usando os dados FILTRADOS
    final services = _filteredServices;
    final sales = _filteredSales;
    final expenses = _filteredExpenses;

    // Recalcular tech performance baseada no filtro
    Map<String, Map<String, dynamic>> techPerformance = {};
    for (var service in services) {
      if (!techPerformance.containsKey(service.technicianName)) {
        techPerformance[service.technicianName] = {'count': 0, 'revenue': 0.0};
      }
      techPerformance[service.technicianName]!['count'] += 1;
      techPerformance[service.technicianName]!['revenue'] += service.value;
    }

    final monthLabel = '${_selectedDate.month.toString().padLeft(2,'0')}/${_selectedDate.year}';

    return DefaultTabController(
      length: 4, // Aumentado para 4 abas
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Relatório Financeiro'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Resumo'),
              Tab(text: 'Despesas'), // Nova Aba
              Tab(text: 'Técnicos & Serviços'),
              Tab(text: 'Vendas'),
            ],
          ),
        ),
        body: Column(
          children: [
            // --- SELETOR DE MÊS ---
            Container(
              color: Colors.blue.shade50,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _previousMonth,
                  ),
                  Text(
                    monthLabel,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ),
            
            // --- CONTEÚDO DAS ABAS ---
            Expanded(
              child: TabBarView(
                children: [
                  _buildOverviewTab(services, sales, expenses, techPerformance, generateFinancialReportPdf),
                  _buildExpensesTab(expenses), // Conteúdo Nova Aba
                  _buildServicesTab(services, techPerformance),
                  _buildSalesTab(sales),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    List<ServiceRecord> services, 
    List<SalesRecord> sales, 
    List<ExpenseRecord> expenses,
    Map<String, Map<String, dynamic>> techPerformance,
    VoidCallback onGeneratePdf,
  ) {
    double totalServiceRevenue = services.fold(0, (sum, item) => sum + item.value);
    double totalSalesRevenue = sales.fold(0, (sum, item) => sum + item.totalValue);
    double totalExpenses = expenses.where((e) => e.paymentDate != null).fold(0, (sum, item) => sum + item.value);
    
    double totalRevenue = totalServiceRevenue + totalSalesRevenue;
    double netProfit = totalRevenue - totalExpenses;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card de Lucro Líquido
          Card(
            color: netProfit >= 0 ? Colors.green[800] : Colors.red[800],
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Text('Lucro Líquido (${_selectedDate.month}/${_selectedDate.year})', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    'R\$ ${netProfit.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Detalhamento Rápido
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Entradas',
                  value: 'R\$ ${totalRevenue.toStringAsFixed(2)}',
                  count: '${services.length + sales.length} ops',
                  color: Colors.blue,
                  icon: Icons.arrow_upward,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryCard(
                  title: 'Saídas (Pagas)',
                  value: 'R\$ ${totalExpenses.toStringAsFixed(2)}',
                  count: '${expenses.where((e) => e.paymentDate != null).length} contas',
                  color: Colors.red,
                  icon: Icons.arrow_downward,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          
          // Botão Gerar PDF
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onGeneratePdf,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.picture_as_pdf),
              label: Text('RELATÓRIO DE LUCROS (${_selectedDate.month}/${_selectedDate.year})'),
            ),
          ),
          
          const SizedBox(height: 24),
          const Text('Top Técnicos (Este Mês)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          if (techPerformance.isEmpty)
             const Text('Nenhum dado de técnico para este período.', style: TextStyle(color: Colors.grey)),

          ...techPerformance.entries.map((entry) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(child: Text(entry.key[0])),
                title: Text(entry.key),
                subtitle: Text('${entry.value['count']} chamados resolvidos'),
                trailing: Text(
                  'R\$ ${entry.value['revenue'].toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildExpensesTab(List<ExpenseRecord> expenses) {
    return Column(
      children: [
        // Formulário de Cadastro
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lançar Nova Despesa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _expenseDescController,
                    decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder(), isDense: true),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _expenseValueController,
                          decoration: const InputDecoration(labelText: 'Valor', prefixText: 'R\$ ', border: OutlineInputBorder(), isDense: true),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _expenseCategory,
                          items: const [
                            DropdownMenuItem(value: 'Fixo', child: Text('Fixo')),
                            DropdownMenuItem(value: 'Variável', child: Text('Variável')),
                            DropdownMenuItem(value: 'Investimento', child: Text('Investimento')),
                          ],
                          onChanged: (val) => setState(() => _expenseCategory = val!),
                          decoration: const InputDecoration(labelText: 'Categoria', border: OutlineInputBorder(), isDense: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, true),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Vencimento', border: OutlineInputBorder(), isDense: true),
                            child: Text(_expenseDueDate == null ? 'Selecione' : DateFormat('dd/MM/yyyy').format(_expenseDueDate!)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, false),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Pagamento (Opcional)', border: OutlineInputBorder(), isDense: true),
                            child: Text(_expensePaymentDate == null ? 'Selecione' : DateFormat('dd/MM/yyyy').format(_expensePaymentDate!)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addExpense,
                      icon: const Icon(Icons.save), 
                      label: const Text('SALVAR DESPESA'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const Divider(),

        // Lista de Despesas
        const Text('Despesas do Mês', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Expanded(
          child: expenses.isEmpty
              ? const Center(child: Text('Nenhuma despesa registrada neste mês.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    final bool isPaid = expense.paymentDate != null;
                    return Card(
                      color: isPaid ? Colors.white : Colors.orange[50],
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPaid ? Colors.green : Colors.orange,
                          child: Icon(isPaid ? Icons.check : Icons.hourglass_bottom, color: Colors.white),
                        ),
                        title: Text(expense.description),
                        subtitle: Text('Vence em: ${DateFormat('dd/MM/yy').format(expense.dueDate)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('R\$ ${expense.value.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                            Text(isPaid ? 'PAGO' : 'PENDENTE', style: TextStyle(color: isPaid ? Colors.green : Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildServicesTab(List<ServiceRecord> services, Map<String, Map<String, dynamic>> techPerformance) {
    if (services.isEmpty) {
      return const Center(child: Text('Nenhum serviço registrado neste mês.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Desempenho da Equipe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        // Tabela resumida
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Técnico')),
              DataColumn(label: Text('Chamados')),
              DataColumn(label: Text('Faturamento')),
            ],
            rows: techPerformance.entries.map((entry) {
              return DataRow(cells: [
                DataCell(Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(entry.value['count'].toString())),
                DataCell(Text('R\$ ${entry.value['revenue'].toStringAsFixed(2)}')),
              ]);
            }).toList(),
          ),
        ),
        const Divider(height: 32),
        const Text('Histórico de Serviços', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          itemBuilder: (context, index) {
            final service = services[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.handyman, color: Colors.orange),
                title: Text(service.serviceDescription),
                subtitle: Text('${service.technicianName} • ${service.date.day}/${service.date.month}'),
                trailing: Text(
                  'R\$ ${service.value.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSalesTab(List<SalesRecord> sales) {
    if (sales.isEmpty) {
      return const Center(child: Text('Nenhuma venda registrada neste mês.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sales.length,
      itemBuilder: (context, index) {
        final sale = sales[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.point_of_sale, color: Colors.teal),
            title: Text(sale.productName),
            subtitle: Text('Vendedor: ${sale.sellerName} • Qtd: ${sale.quantity}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'R\$ ${sale.totalValue.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
                Text(
                  '${sale.date.day}/${sale.date.month}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String count;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, spreadRadius: 2),
        ],
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(count, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
