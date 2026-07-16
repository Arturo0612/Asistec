import 'package:cloud_firestore/cloud_firestore.dart';

enum TipoRecurso { pdf, doc, link }

// =========================================================
// MODELO
// =========================================================
class ItemRecurso {
  final String id;
  final String claseId;
  final String titulo;
  final String descripcion;
  final TipoRecurso tipo;
  final String url;
  final DateTime fechaSubida;

  ItemRecurso({
    required this.id,
    required this.claseId,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.url,
    required this.fechaSubida,
  });

  factory ItemRecurso.fromMap(String id, Map<String, dynamic> d) {
    TipoRecurso tipo;
    switch (d['tipo']) {
      case 'pdf':
        tipo = TipoRecurso.pdf;
        break;
      case 'doc':
        tipo = TipoRecurso.doc;
        break;
      default:
        tipo = TipoRecurso.link;
    }
    return ItemRecurso(
      id: id,
      claseId: d['claseId'] ?? '',
      titulo: d['titulo'] ?? '',
      descripcion: d['descripcion'] ?? '',
      tipo: tipo,
      url: d['url'] ?? '',
      fechaSubida: d['fechaSubida'] != null
          ? (d['fechaSubida'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

class RecursosService {
  final _db = FirebaseFirestore.instance;
  // =========================================================
  // AGREGAR LINK
  // =========================================================
  Future<void> agregarLink({
    required String claseId,
    required String titulo,
    required String descripcion,
    required String url,
  }) async {
    await _db.collection('recursos').add({
      'claseId': claseId,
      'titulo': titulo,
      'descripcion': descripcion,
      'tipo': TipoRecurso.link.name,
      'url': url,
      'fechaSubida': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ItemRecurso>> obtenerRecursos(String claseId) {
    return _db
        .collection('recursos')
        .where('claseId', isEqualTo: claseId)
        .orderBy('fechaSubida', descending: false)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => ItemRecurso.fromMap(d.id, d.data())).toList());
  }
  // =========================================================
  // ELIMINAR RECURSO
  // =========================================================
  Future<void> eliminarItem(ItemRecurso item) async {
    await _db.collection('recursos').doc(item.id).delete();
  }
}