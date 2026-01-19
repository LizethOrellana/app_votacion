import 'package:flutter/material.dart';
import '../models/lenguaje_model.dart';
import '../services/firebase_service.dart';
import 'success_screen.dart'; // Asegúrate de crear este archivo

class HomeScreen extends StatelessWidget {
  final String cedula;
  const HomeScreen({super.key, required this.cedula});

  @override
  Widget build(BuildContext context) {
    final service = FirebaseService();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Panel de Votación", style: TextStyle(fontSize: 18)),
            Text(
              "Votante: $cedula",
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<Lenguaje>>(
        stream: service.getLenguajes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No hay candidatos registrados"));
          }

          final lista = snapshot.data!;
          int total = lista.fold(0, (sum, item) => sum + item.votos);

          return Column(
            children: [
              _buildResumen(total),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Candidatos Disponibles",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, index) {
                    final item = lista[index];
                    double porc = total > 0 ? (item.votos / total) : 0;
                    return _cardOpcion(context, item, porc, service);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResumen(int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.indigo, Colors.blueAccent],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "TOTAL DE VOTOS EN LA NUBE",
            style: TextStyle(color: Colors.white70, letterSpacing: 1.2),
          ),
          Text(
            "$total",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 45,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardOpcion(
    BuildContext context,
    Lenguaje item,
    double porc,
    FirebaseService service,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            ListTile(
              title: Text(
                item.id.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              subtitle: Text("${item.votos} votos registrados"),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _confirmarVoto(context, item.id, service),
                child: const Text("VOTAR"),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: porc,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                    backgroundColor: Colors.grey[200],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "${(porc * 100).toStringAsFixed(1)}%",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmarVoto(
    BuildContext context,
    String id,
    FirebaseService service,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmación"),
        content: Text(
          "¿Confirma su voto por ${id.toUpperCase()}?\n\nEsta acción es irreversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCELAR"),
          ),
          ElevatedButton(
            onPressed: () async {
              // Pantalla de carga
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );

              try {
                await service.emitirVoto(cedula, id);
                if (context.mounted) {
                  Navigator.pop(context); // Quitar carga
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SuccessScreen(opcion: id),
                    ),
                  );
                }
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("Error al votar")));
              }
            },
            child: const Text("SÍ, VOTAR"),
          ),
        ],
      ),
    );
  }
}
