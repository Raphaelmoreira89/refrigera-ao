
// Modelos de dados
class ServiceRecord {
  final String id;
  final String technicianName;
  final String serviceDescription;
  final DateTime date;
  final double value;
  final String? clientId; // Associando serviço ao cliente

  ServiceRecord(this.id, this.technicianName, this.serviceDescription, this.date, this.value, {this.clientId});
}

class SalesRecord {
  final String id;
  final String sellerName;
  final String productName;
  final int quantity;
  final double totalValue;
  final DateTime date;
  final String? clientId; // Associando venda ao cliente

  SalesRecord(this.id, this.sellerName, this.productName, this.quantity, this.totalValue, this.date, {this.clientId});
}

class ExpenseRecord {
  final String id;
  final String description;
  final double value;
  final DateTime dueDate;
  final DateTime? paymentDate;
  final String category;

  ExpenseRecord({
    required this.id,
    required this.description,
    required this.value,
    required this.dueDate,
    this.paymentDate,
    this.category = 'Geral',
  });
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String? address;
  final String? cpf;

  Client({required this.id, required this.name, required this.phone, this.address, this.cpf});
}

class Supplier {
  final String id;
  final String name;
  final String phone;
  final String cnpj;
  final String? address;

  Supplier({required this.id, required this.name, required this.phone, required this.cnpj, this.address});
}

class Product {
  String name;
  String barcode;
  int quantity;
  double costPrice;
  double salePrice;
  double weight;

  Product({
    required this.name,
    required this.barcode,
    required this.quantity,
    required this.costPrice,
    required this.salePrice,
    this.weight = 0.0,
  });
}

class ServiceOrder {
  final String id;
  final String clientName;
  final String title;
  final String description;
  final String priority;
  final String technician;
  final DateTime createdAt;
  String status; // Removido final para permitir atualização

  ServiceOrder({
    required this.id,
    required this.clientName,
    required this.title,
    required this.description,
    required this.priority,
    required this.technician,
    required this.createdAt,
    this.status = 'Aberto',
  });
}

class Employee {
  String name;
  String phone;
  String address;
  String role;

  Employee({
    required this.name,
    required this.phone,
    required this.address,
    required this.role,
  });
}

// Dados Mockados Compartilhados
class MockData {
  static final List<Client> clients = [
    Client(id: '1', name: 'Maria Silva', phone: '(11) 99999-1111', address: 'Rua das Flores, 123'),
    Client(id: '2', name: 'José Oliveira', phone: '(11) 98888-2222', cpf: '123.456.789-00'),
  ];
  
  static final List<Supplier> suppliers = [
    Supplier(id: '1', name: 'Distribuidora FrioPeças', phone: '(11) 3333-4444', cnpj: '12.345.678/0001-90', address: 'Av. Industrial, 500'),
    Supplier(id: '2', name: 'Global Climatização', phone: '(21) 2222-5555', cnpj: '98.765.432/0001-10', address: 'Rua do Porto, 80'),
  ];

  static final List<Product> products = [
    Product(name: 'Gás Refrigerante R410A', barcode: '789123456', quantity: 3, costPrice: 400.0, salePrice: 650.0, weight: 11.3), // Baixo estoque
    Product(name: 'Capacitor 45uF', barcode: '789654321', quantity: 50, costPrice: 15.0, salePrice: 45.0, weight: 0.2),
    Product(name: 'Tubo de Cobre 1/4"', barcode: '123456789', quantity: 100, costPrice: 20.0, salePrice: 40.0, weight: 1.0),
    Product(name: 'Fita Isolante', barcode: '111222333', quantity: 2, costPrice: 5.0, salePrice: 15.0, weight: 0.1), // Baixo estoque
  ];

  static final List<Employee> employees = [
    Employee(name: 'Carlos Silva', phone: '(11) 98765-4321', address: 'Rua A, 123', role: 'Técnico'),
    Employee(name: 'Ana Souza', phone: '(11) 91234-5678', address: 'Av. B, 456', role: 'Vendedora'),
    Employee(name: 'João Santos', phone: '(11) 97777-6666', address: 'Rua C, 789', role: 'Técnico'),
  ];

  static final List<ServiceOrder> serviceOrders = [
    ServiceOrder(
      id: '1', 
      clientName: 'Cliente Antigo', 
      title: 'Ar condicionado vazando', 
      description: 'Pingando muito na sala', 
      priority: 'Média', 
      technician: 'Carlos Silva', 
      createdAt: DateTime.now().subtract(const Duration(days: 8)) // Mais de 1 semana
    ),
    ServiceOrder(
      id: '2', 
      clientName: 'Cliente Novo', 
      title: 'Instalação', 
      description: 'Instalar 2 splits', 
      priority: 'Alta', 
      technician: 'João Santos', 
      createdAt: DateTime.now().subtract(const Duration(days: 2))
    ),
  ];

  static final List<ServiceRecord> services = [
    ServiceRecord('1', 'Carlos Silva', 'Instalação Ar Split 9000 BTUs', DateTime.now().subtract(const Duration(days: 1)), 350.00, clientId: '1'),
    ServiceRecord('2', 'Carlos Silva', 'Limpeza e Higienização', DateTime.now().subtract(const Duration(days: 2)), 150.00, clientId: '1'),
    ServiceRecord('3', 'João Santos', 'Troca de Capacitor', DateTime.now().subtract(const Duration(days: 1)), 180.00, clientId: '2'),
    ServiceRecord('4', 'Carlos Silva', 'Carga de Gás', DateTime.now().subtract(const Duration(days: 5)), 250.00),
    ServiceRecord('5', 'João Santos', 'Manutenção Preventiva', DateTime.now().subtract(const Duration(days: 3)), 200.00),
  ];

  static final List<SalesRecord> sales = [
    SalesRecord('1', 'Ana Souza', 'Gás R410A (Garrafa)', 1, 650.00, DateTime.now().subtract(const Duration(days: 1)), clientId: '2'),
    SalesRecord('2', 'Ana Souza', 'Suporte Condensadora', 2, 120.00, DateTime.now().subtract(const Duration(days: 3))),
    SalesRecord('3', 'Marcos Oliveira', 'Fita PVC', 5, 25.00, DateTime.now().subtract(const Duration(hours: 4))),
    SalesRecord('4', 'Ana Souza', 'Controle Remoto Universal', 3, 90.00, DateTime.now().subtract(const Duration(days: 2)), clientId: '1'),
  ];
  
  static final List<ExpenseRecord> expenses = [
    ExpenseRecord(id: '1', description: 'Aluguel da Loja', value: 1500.00, dueDate: DateTime.now().subtract(const Duration(days: 10)), paymentDate: DateTime.now().subtract(const Duration(days: 10)), category: 'Fixo'),
    ExpenseRecord(id: '2', description: 'Conta de Luz', value: 350.00, dueDate: DateTime.now().subtract(const Duration(days: 5)), paymentDate: DateTime.now().subtract(const Duration(days: 5)), category: 'Variável'),
    ExpenseRecord(id: '3', description: 'Internet', value: 120.00, dueDate: DateTime.now().subtract(const Duration(days: 15)), category: 'Fixo'), // Pendente
  ];

  static double getTotalRevenue() {
    double totalService = services.fold(0, (sum, item) => sum + item.value);
    double totalSales = sales.fold(0, (sum, item) => sum + item.totalValue);
    return totalService + totalSales;
  }
}
