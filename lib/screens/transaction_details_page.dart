import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'database/database_helper.dart';
import 'models/transacao.dart';

class TransactionDetailsPage extends StatelessWidget {
  final Transacao transacao;

  const TransactionDetailsPage({super.key, required this.transacao});

  @override
  Widget build(BuildContext context) {
    DateTime dataObj = DateTime.parse(transacao.data);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalhes da Transação"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.pushNamed(context, '/editar_transacao',
                  arguments: transacao);
            },
            tooltip: "Editar",
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Confirmar Exclusão"),
                  content: const Text(
                      "Deseja realmente excluir esta transação?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text("Cancelar"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text("Excluir",
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await DatabaseHelper.instance.delete(transacao.id!);
                if (context.mounted) Navigator.pop(context);
              }
            },
            tooltip: "Excluir",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: transacao.tipo == 'Receita'
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            transacao.tipo == 'Receita'
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: transacao.tipo == 'Receita'
                                ? Colors.green
                                : Colors.red,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                transacao.descricao,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                transacao.tipo,
                                style: TextStyle(
                                  color: transacao.tipo == 'Receita'
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    _buildInfoRow(Icons.attach_money, "Valor",
                        "R\$ ${transacao.valor.toStringAsFixed(2)}"),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.calendar_today, "Data",
                        DateFormat('dd/MM/yyyy').format(dataObj)),
                    if (transacao.estabelecimento != null &&
                        transacao.estabelecimento!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.store, "Estabelecimento",
                          transacao.estabelecimento!),
                    ],
                    if (transacao.latitude != null) ...[
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.location_on, "Localização",
                          "${transacao.latitude!.toStringAsFixed(4)}, ${transacao.longitude!.toStringAsFixed(4)}"),
                    ],
                  ],
                ),
              ),
            ),

            if (transacao.latitude != null && transacao.longitude != null) ...[
              const SizedBox(height: 16),
              const Text(
                "Local da Transação",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 250,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                          transacao.latitude!, transacao.longitude!),
                      zoom: 16.0,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId('transacao_location'),
                        position: LatLng(
                            transacao.latitude!, transacao.longitude!),
                        infoWindow: InfoWindow(
                          title: transacao.descricao,
                          snippet:
                              "R\$ ${transacao.valor.toStringAsFixed(2)}",
                        ),
                      ),
                    },
                    myLocationEnabled: false,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                    liteModeEnabled: true,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 8),
        Text("$label: ", style: const TextStyle(color: Colors.grey)),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
