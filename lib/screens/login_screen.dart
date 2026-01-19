import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _cedulaController = TextEditingController();
  final _service = FirebaseService();
  bool _cargando = false;

  void _ingresar() async {
    String cedula = _cedulaController.text.trim();
    if (cedula.length < 10) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Cédula incompleta")));
      return;
    }

    setState(() => _cargando = true);
    bool yaVoto = await _service.verificarSiYaVoto(cedula);
    setState(() => _cargando = false);

    if (yaVoto) {
      _mostrarAlerta();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(cedula: cedula)),
      );
    }
  }

  void _mostrarAlerta() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning, color: Colors.orange, size: 40),
        title: const Text("Ya votó"),
        content: const Text("Esta cédula ya registra un voto en el sistema."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.how_to_vote, size: 80, color: Colors.indigo),
              const SizedBox(height: 20),
              const Text(
                "Elecciones 2026",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text("Ingrese su identificación para continuar"),
              const SizedBox(height: 40),
              TextField(
                controller: _cedulaController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Cédula de Identidad",
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _cargando ? null : _ingresar,
                  child: _cargando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("INGRESAR"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
