import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database/database_helper.dart';
import 'models/transacao.dart';

class EditarTransacaoPage extends StatefulWidget {
  final Transacao transacao;

  const EditarTransacaoPage({super.key, required this.transacao});

  @override
  State<EditarTransacaoPage> createState() => _EditarTransacaoPageState();
}

class _EditarTransacaoPageState extends State<EditarTransacaoPage> {
  late TextEditingController _descController;
  late TextEditingController _valorController;
  late TextEditingController _estabelecimentoController;
  late String _tipoSelecionado;
  late DateTime _dataSelecionada;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController(text: widget.transacao.descricao);
    _valorController =
        TextEditingController(text: widget.transacao.valor.toStringAsFixed(2));
    _estabelecimentoController =
        TextEditingController(text: widget.transacao.estabelecimento ?? '');
    _tipoSelecionado = widget.transacao.tipo;
    _dataSelecionada = DateTime.parse(widget.transacao.data);
  }

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? selecionada = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selecionada != null && selecionada != _dataSelecionada) {
      setState(() {
        _dataSelecionada = selecionada;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Transação"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _estabelecimentoController,
              decoration: const InputDecoration(
                labelText: "Estabelecimento",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: "Descrição",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _valorController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Valor (R\$)",
                border: OutlineInputBorder(),
                prefixText: "R\$ ",
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: ['Receita', 'Despesa'].map((tipo) {
                return DropdownMenuItem(value: tipo, child: Text(tipo));
              }).toList(),
              onChanged: (val) => setState(() => _tipoSelecionado = val!),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                  "Data: ${DateFormat('dd/MM/yyyy').format(_dataSelecionada)}"),
              trailing: const Icon(Icons.calendar_today, color: Colors.green),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              onTap: () => _selecionarData(context),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_descController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Preencha a descrição!")),
                    );
                    return;
                  }

                  if (_valorController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Preencha o valor!")),
                    );
                    return;
                  }

                  try {
                    String valorTexto =
                        _valorController.text.replaceAll(',', '.');
                    double valorFinal = double.parse(valorTexto);

                    final t = Transacao(
                      id: widget.transacao.id,
                      descricao: _descController.text,
                      valor: valorFinal,
                      tipo: _tipoSelecionado,
                      data: _dataSelecionada.toIso8601String(),
                      latitude: widget.transacao.latitude,
                      longitude: widget.transacao.longitude,
                      estabelecimento:
                          _estabelecimentoController.text.isNotEmpty
                              ? _estabelecimentoController.text
                              : null,
                    );

                    await DatabaseHelper.instance.update(t);

                    if (context.mounted) {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Erro: Valor numérico inválido!")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.save),
                label: const Text("SALVAR ALTERAÇÕES",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
