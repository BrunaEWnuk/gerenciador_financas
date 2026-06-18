import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'database/database_helper.dart';
import 'models/registro_localizacao.dart';
import 'maps_page.dart';

class SensorPage extends StatefulWidget {
  const SensorPage({super.key});

  @override
  State<SensorPage> createState() => _SensorPageState();
}

class _SensorPageState extends State<SensorPage> {
  StreamSubscription<Position>? _subscription;
  Position? _ultimaPosicao;
  final List<RegistroLocalizacao> _registros = [];
  bool _carregando = true;

  bool get _monitorando => _subscription != null;

  @override
  void initState() {
    super.initState();
    _carregarHistorico();
  }

  Future<void> _carregarHistorico() async {
    final dados = await DatabaseHelper.instance.getAllLocalizacoes();
    setState(() {
      _registros.clear();
      _registros.addAll(dados.map((m) => RegistroLocalizacao.fromMap(m)));
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sensor GPS"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildControles(),
          const Divider(),
          _buildStatusAtual(),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Histórico de Localizações (Persistido)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(child: _buildListaHistorico()),
        ],
      ),
    );
  }

  Widget _buildControles() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton.icon(
            onPressed:
                _monitorando ? _pararMonitoramento : _iniciarMonitoramento,
            icon: Icon(_monitorando ? Icons.stop : Icons.play_arrow),
            label: Text(_monitorando ? "Parar" : "Monitorar"),
            style: ElevatedButton.styleFrom(
              backgroundColor: _monitorando ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _limparHistorico,
            icon: const Icon(Icons.delete_sweep),
            label: const Text("Limpar"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              if (_registros.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MapsPage(registros: _registros),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Nenhum registro para exibir no mapa.')),
                );
              }
            },
            icon: const Icon(Icons.map),
            label: const Text("Ver Mapa"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade800,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusAtual() {
    if (_ultimaPosicao == null) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text("Nenhuma localização capturada no momento."),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text("Última Captura:",
              style: TextStyle(fontWeight: FontWeight.bold)),
          Text("Lat: ${_ultimaPosicao!.latitude.toStringAsFixed(6)}"),
          Text("Long: ${_ultimaPosicao!.longitude.toStringAsFixed(6)}"),
        ],
      ),
    );
  }

  Widget _buildListaHistorico() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_registros.isEmpty) {
      return const Center(child: Text("Nenhum registro salvo."));
    }
    return ListView.builder(
      itemCount: _registros.length,
      itemBuilder: (context, index) {
        final reg = _registros[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.location_on, color: Colors.blue),
            title: Text(
                "Lat: ${reg.latitude.toStringAsFixed(4)} | Long: ${reg.longitude.toStringAsFixed(4)}"),
            subtitle: Text("Data: ${reg.data}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () => _removerRegistro(reg.id!),
            ),
          ),
        );
      },
    );
  }

  Future<void> _iniciarMonitoramento() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Serviço de localização desativado.')));
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _subscription =
        Geolocator.getPositionStream(locationSettings: settings)
            .listen((Position position) {
      _salvarLocalizacao(position);
    });

    setState(() {});
  }

  void _pararMonitoramento() {
    _subscription?.cancel();
    setState(() {
      _subscription = null;
    });
  }

  Future<void> _salvarLocalizacao(Position position) async {
    final novoRegistro = {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'data': DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
    };

    await DatabaseHelper.instance.insertLocalizacao(novoRegistro);
    _ultimaPosicao = position;
    _carregarHistorico();
  }

  Future<void> _limparHistorico() async {
    await DatabaseHelper.instance.clearLocalizacoes();
    _carregarHistorico();
  }

  Future<void> _removerRegistro(int id) async {
    await DatabaseHelper.instance.deleteLocalizacao(id);
    _carregarHistorico();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
