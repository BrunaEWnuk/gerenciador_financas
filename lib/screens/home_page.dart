import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database/database_helper.dart';
import 'models/transacao.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Minhas Finanças"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.pushNamed(context, '/mapa_despesas'),
            tooltip: "Mapa de Despesas",
          ),
          IconButton(
            icon: const Icon(Icons.location_on),
            onPressed: () => Navigator.pushNamed(context, '/sensor'),
            tooltip: "Sensor GPS",
          ),
        ],
      ),
      body: FutureBuilder<List<Transacao>>(
        future: DatabaseHelper.instance.getAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Nenhuma transação encontrada.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Toque no + para adicionar",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final transacoes = snapshot.data!;

          double saldoTotal = transacoes.fold(
              0.0,
              (sum, item) =>
                  item.tipo == 'Receita' ? sum + item.valor : sum - item.valor);

          double totalReceitas = transacoes
              .where((t) => t.tipo == 'Receita')
              .fold(0.0, (sum, item) => sum + item.valor);

          double totalDespesas = transacoes
              .where((t) => t.tipo == 'Despesa')
              .fold(0.0, (sum, item) => sum + item.valor);

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.shade700,
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    const Text("Saldo Atual",
                        style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      "R\$ ${saldoTotal.toStringAsFixed(2)}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildResumoItem(
                            "Receitas", totalReceitas, Colors.greenAccent),
                        _buildResumoItem(
                            "Despesas", totalDespesas, Colors.redAccent),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: transacoes.length,
                  itemBuilder: (context, index) {
                    final t = transacoes[index];
                    DateTime dataObj = DateTime.parse(t.data);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: t.tipo == 'Receita'
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            t.tipo == 'Receita'
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color:
                                t.tipo == 'Receita' ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(t.descricao,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat('dd/MM/yyyy').format(dataObj)),
                            if (t.estabelecimento != null &&
                                t.estabelecimento!.isNotEmpty)
                              Text(
                                t.estabelecimento!,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600),
                              ),
                            if (t.latitude != null)
                              Row(
                                children: [
                                  Icon(Icons.location_on,
                                      size: 12, color: Colors.grey.shade500),
                                  const SizedBox(width: 2),
                                  Text(
                                    "Com localização",
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        trailing: Text(
                          "R\$ ${t.valor.toStringAsFixed(2)}",
                          style: TextStyle(
                            color:
                                t.tipo == 'Receita' ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () async {
                          await Navigator.pushNamed(
                              context, '/transaction_details',
                              arguments: t);
                          setState(() {});
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () async {
          await Navigator.pushNamed(context, '/nova_transacao');
          setState(() {});
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildResumoItem(String label, double valor, Color cor) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: cor, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          "R\$ ${valor.toStringAsFixed(2)}",
          style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}
