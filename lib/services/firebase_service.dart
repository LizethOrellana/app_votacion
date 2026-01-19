import 'package:app_votacion/models/lenguaje_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Verifica si la cédula ya existe en la colección de votantes
  Future<bool> verificarSiYaVoto(String cedula) async {
    final doc = await _db.collection('votantes').doc(cedula).get();
    return doc.exists;
  }

  // Escucha los lenguajes en tiempo real
  Stream<List<Lenguaje>> getLenguajes() {
    return _db
        .collection('lenguajes')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Lenguaje.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  // Proceso de votación atómico: Registra voto y bloquea cédula
  Future<void> emitirVoto(String cedula, String lenguajeId) async {
    WriteBatch batch = _db.batch();

    // 1. Aumentar voto
    DocumentReference langRef = _db.collection('lenguajes').doc(lenguajeId);
    batch.update(langRef, {'votos': FieldValue.increment(1)});

    // 2. Registrar votante para bloquearlo
    DocumentReference votanteRef = _db.collection('votantes').doc(cedula);
    batch.set(votanteRef, {'fecha': DateTime.now(), 'voto_por': lenguajeId});

    await batch.commit();
  }
}
