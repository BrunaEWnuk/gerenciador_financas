import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'models/registro_localizacao.dart';

class MapsPage extends StatefulWidget {
  final List<RegistroLocalizacao> registros;

  const MapsPage({super.key, required this.registros});

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  late GoogleMapController mapController;

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    Set<Marker> markers = widget.registros.map((reg) {
      return Marker(
        markerId: MarkerId(reg.id.toString()),
        position: LatLng(reg.latitude, reg.longitude),
        infoWindow: InfoWindow(
          title: "Capturado em:",
          snippet: reg.data,
        ),
      );
    }).toSet();

    LatLng initialPosition = widget.registros.isNotEmpty
        ? LatLng(
            widget.registros.first.latitude, widget.registros.first.longitude)
        : const LatLng(-23.5505, -46.6333);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Visualização no Mapa"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: initialPosition,
          zoom: 15.0,
        ),
        markers: markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
    );
  }
}
