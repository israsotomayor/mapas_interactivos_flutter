import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'models/maker_model.dart';
import 'db/database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mapa - Marcadores',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const MapPage(),
    );
  }
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Set<Marker> _markers = {};
  List<MarkerModel> _listaMarcadores = [];
  GoogleMapController? _mapController;

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(-0.180653, -78.467834), // Quito
    zoom: 5.5,
  );

  @override
  void initState() {
    super.initState();
    _loadMarkersFromDb();
  }

  Future<void> _loadMarkersFromDb() async {
    final saved = await _dbHelper.getAllMarkers();
    setState(() {
      _listaMarcadores = saved;
      _markers.clear();
      for (final m in saved) {
        _markers.add(Marker(
          markerId: MarkerId('db_${m.id}'),
          position: LatLng(m.latitude, m.longitude),
          infoWindow: InfoWindow(
            title: m.title,
            snippet: 'Toque para eliminar',
          ),
          onTap: () => _onDbMarkerTap(m),
        ));
      }
    });
  }

  void _onDbMarkerTap(MarkerModel m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(m.title),
        content: const Text('¿Deseas eliminar este marcador?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              if (m.id != null) await _dbHelper.deleteMarker(m.id!);
              Navigator.pop(context);
              await _loadMarkersFromDb();
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _onMapLongPress(LatLng pos) {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Guardar marcador'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Título'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              final markerModel = MarkerModel(
                latitude: pos.latitude,
                longitude: pos.longitude,
                title: title,
              );
              await _dbHelper.insertMarker(markerModel);
              Navigator.pop(context);
              await _loadMarkersFromDb();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _dbHelper.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcadores guardados'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMarkersFromDb,
            tooltip: 'Recargar marcadores',
          )
        ],
      ),
      body: Column(
        children: [
          // Mapa (2/3 de pantalla)
          Expanded(
            flex: 2,
            child: GoogleMap(
              initialCameraPosition: _initialCamera,
              onMapCreated: (controller) => _mapController = controller,
              markers: _markers,
              onLongPress: _onMapLongPress,
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
            ),
          ),
          // Listado (1/3 de pantalla)
          Expanded(
            flex: 1,
            child: _listaMarcadores.isEmpty
                ? const Center(child: Text('No hay marcadores guardados'))
                : ListView.builder(
                    itemCount: _listaMarcadores.length,
                    itemBuilder: (context, index) {
                      final m = _listaMarcadores[index];
                      return ListTile(
                        leading: const Icon(Icons.place, color: Colors.red),
                        title: Text(m.title),
                        subtitle: Text(
                          "Lat: ${m.latitude.toStringAsFixed(5)}, Lng: ${m.longitude.toStringAsFixed(5)}",
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () async {
                            if (m.id != null) {
                              await _dbHelper.deleteMarker(m.id!);
                              await _loadMarkersFromDb();
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (_markers.isNotEmpty) {
            final first = _markers.first.position;
            await _mapController?.animateCamera(CameraUpdate.newLatLngZoom(first, 15));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No hay marcadores guardados')),
            );
          }
        },
        icon: const Icon(Icons.my_location),
        label: const Text('Ir a marcador'),
      ),
    );
  }
}
