import 'package:flutter/material.dart';
import 'car_controller.dart';

class CarPage extends StatefulWidget {
  const CarPage({super.key});

  @override
  State<CarPage> createState() => _CarPageState();
}

class _CarPageState extends State<CarPage> {
  String status = 'Ubicación actual no leída aún.';
  String saved = 'Sin ubicación guardada.';
  ({double lat, double lng})? savedCoords;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Where's My Car Jenni, Fer, Dari")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Card(text: status),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Recordar aquí'),
                    onPressed: _onRemember,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Card(text: saved),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.directions_outlined),
                    label: const Text('Ir al coche'),
                    onPressed: savedCoords == null ? null : _onGoToCar,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Borrar ubicación guardada',
                  onPressed: savedCoords == null ? null : _onClear,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onRemember() async {
    setState(() => status = 'Leyendo ubicación...');
    try {
      final res = await CarController.rememberHere();
      setState(() {
        status = 'Actual: ${res.address} (${res.lat.toStringAsFixed(6)}, ${res.lng.toStringAsFixed(6)})';
        savedCoords = (lat: res.lat, lng: res.lng);
        saved = 'Guardado: ${res.lat.toStringAsFixed(6)}, ${res.lng.toStringAsFixed(6)}';
      });
    } catch (e) {
      setState(() => status = 'Error: $e');
    }
  }

  Future<void> _onGoToCar() async {
    final c = savedCoords!;
    try {
      await CarController.openDirections(lat: c.lat, lng: c.lng);
    } catch (e) {
      setState(() => saved = 'Error al abrir mapas: $e');
    }
  }

Future<void> _onClear() async {
  await CarController.clearSaved();
  setState(() {
    savedCoords = null;
    saved = 'Sin ubicación guardada.';
  });
}

}

class _Card extends StatelessWidget {
  final String text;
  const _Card({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(text),
    );
  }
}
