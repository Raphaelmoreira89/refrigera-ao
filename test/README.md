# Sistema de Refrigeração

Bem-vindo ao **Sistema de Refrigeração**, um ecossistema completo em Flutter para gestão de assistência técnica e vendas de peças. O aplicativo oferece uma experiência personalizada para Administradores, Vendedores e Técnicos.

---

## 🚀 Funcionalidades Principais

### 🏛️ Painel do Administrador (Gestão Total)
*   **Monitoramento Financeiro:** Visualização em tempo real da "Entrada Total" (Vendas + Serviços).
*   **Gestão de Equipe:** Cadastro e gerenciamento de funcionários com definição de cargos (Admin, Vendedor, Técnico).
*   **Controle de Inventário:**
    *   Cadastro completo de produtos (Preço de custo, venda, peso, código de barras).
    *   Filtro de busca inteligente.
    *   Exportação de relatórios em PDF, Excel e simulação de importação XML.
*   **Módulo Financeiro Avançado:**
    *   Balanço mensal automático (Entradas vs Saídas).
    *   Gestão de Despesas (Fixas, Variáveis, Investimentos) com controle de status de pagamento.
    *   Ranking de desempenho de técnicos por faturamento.
    *   Geração de Relatório de Lucros em PDF por mês selecionado.
*   **Ordens de Serviço:** Abertura de novos chamados com definição de prioridade e atribuição de técnicos.
*   **Gestão de Parceiros:** Cadastros completos de Clientes e Fornecedores com histórico de interações.
*   **Sistema de Alertas Inteligente:** Notificações automáticas para produtos com estoque baixo (< 5 unidades) e chamados atrasados há mais de 7 dias.

### 🛒 Painel do Vendedor (Foco em Vendas)
*   **Leitor de Código de Barras:** Simulação de leitura para consulta rápida de preço e disponibilidade.
*   **Ponto de Venda (PDV):**
    *   Sistema de carrinho com adição múltipla de itens.
    *   Busca preditiva de produtos por nome ou código.
    *   Dedução automática do estoque no fechamento da venda.
    *   Emissão de Nota de Venda/Cupom Fiscal em PDF para impressão.
*   **Consultas Rápidas:** Acesso ao catálogo de produtos, lista de clientes e fornecedores (modo leitura).

### 🛠️ Painel do Técnico (Execução de Campo)
*   **Gestão de Tarefas:** Visualização de chamados pendentes atribuídos especificamente ao técnico.
*   **Fluxo de Execução Padronizado:**
    1.  **Check-in:** Exigência de Foto Inicial do equipamento/local.
    2.  **Execução:** Registro de descrição técnica, valor da mão de obra e custos de peças extras.
    3.  **Check-out:** Exigência de Foto Final para encerramento do chamado.
*   **Integração Financeira:** Registro automático do valor do serviço no financeiro global após a conclusão.
*   **Histórico e Comprovantes:** Acesso a serviços realizados com opção de compartilhar comprovantes via WhatsApp ou E-mail.

---

## 🛠️ Detalhes Técnicos

### Estrutura do Projeto (`lib/`)
*   `main.dart`: Configuração de tema moderno (Material 3), paleta de cores Navy/Ciano e controle de rotas de login.
*   `data/mock_data.dart`: Camada de persistência em memória. Contém os modelos de dados e a lógica de agregação financeira (`getTotalRevenue`).
*   `screens/`:
    *   `admin_dashboard.dart`: Grid responsivo e lógica de alertas.
    *   `financial_screen.dart`: Lógica complexa de filtragem por data e cálculos de lucro/prejuízo.
    *   `sales_screen.dart`: Gestão de estado do carrinho e integração com a biblioteca de impressão.
    *   `service_execution_screen.dart`: Gerenciamento de captura de imagens e fluxo de etapas de serviço.
*   `widgets/`: Componentes reutilizáveis como `DashboardCard` e `CopyrightFooter`.

### Tecnologias Utilizadas
*   **Flutter & Dart:** Framework e linguagem principal.
*   **PDF & Printing:** Para geração de cupons e relatórios gerenciais.
*   **Image Picker:** Captura de fotos para evidências técnicas.
*   **Intl:** Formatação de moedas e datas brasileiras.

---

## 👨‍💻 Como Executar
1. Clone o repositório.
2. Certifique-se de que o ambiente Flutter está configurado.
3. Execute `flutter pub get` para instalar as dependências.
4. Use `flutter run` para iniciar em um emulador ou dispositivo físico.

*Nota: Por se tratar de uma versão com `MockData`, os dados são resetados ao fechar o aplicativo.*
