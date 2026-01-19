class Lenguaje {
  final String id;
  final int votos;

  Lenguaje({required this.id, required this.votos});

  factory Lenguaje.fromFirestore(String id, Map<String, dynamic> data) {
    return Lenguaje(id: id, votos: data['votos'] ?? 0);
  }
}
