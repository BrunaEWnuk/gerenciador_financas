import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'database/database_helper.dart';
import 'models/transacao.dart';

class MapaDespesasPage extends StatefulWidget {
  const MapaDespesasPage({super.key});

  @override
  State<MapaDespesasPage> createState() => _MapaDespesasPageState();
}

class _MapaDespesasPageState extends State<MapaDespesasPage> {
  late GoogleMapController _mapController;
  Set<Marker> _markers = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarTransacoes();
  }

  Future<void> _carregarTransacoes() async {
    final transacoes = await DatabaseHelper.instance.getAll();

    final markers = <Marker>{};
    for (final t in transacoes) {
      if (t.latitude != null && t.longitude != null) {
        markers.add(
          Marker(
            markerId: MarkerId('transacao_${t.id}'),
            position: LatLng(t.latitude!, t.longitude!),
            infoWindow: InfoWindow(
              title: t.descricao,
              snippet:
                  "${t.tipo}: R\$ ${t.valor.toStringAsFixed(2)}",
            ),
            icon: t.tipo == 'Despesa'
                ? BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueRed)
                : BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueGreen),
          ),
        );
      }
    }

    setState(() {
      _markers = markers;
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mapa de Despesas"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _markers.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_off, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        "Nenhuma transação com localização",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Adicione transações para vê-las no mapa",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : GoogleMap(
                  onMapCreated: (controller) => _mapController = controller,
                  initialCameraPosition: CameraPosition(
                    target: _markers.isNotEmpty
                        ? _markers.first.position
                        : const LatLng(-23.5505, -46.6333),
                    zoom: 14.0,
                  ),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: true,
                ),
    );
  }
}
