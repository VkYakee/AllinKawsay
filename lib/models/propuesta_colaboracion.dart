import 'package:cloud_firestore/cloud_firestore.dart';

class PropuestaColaboracion {
  final String id;
  final String tipo;
  final String estado;
  final String cancionId;
  final String cancionTitulo;
  final String titulo;
  final String autor;
  final String letraActual;
  final String letraSugerida;
  final String imagenNumerofoniaUrl;
  final String audioUrl;
  final String descripcion;
  final String usuarioId;
  final String usuarioNombre;
  final DateTime? fecha;

  const PropuestaColaboracion({
    required this.id,
    required this.tipo,
    required this.estado,
    this.cancionId = '',
    this.cancionTitulo = '',
    this.titulo = '',
    this.autor = '',
    this.letraActual = '',
    this.letraSugerida = '',
    this.imagenNumerofoniaUrl = '',
    this.audioUrl = '',
    this.descripcion = '',
    this.usuarioId = '',
    this.usuarioNombre = '',
    this.fecha,
  });

  factory PropuestaColaboracion.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return PropuestaColaboracion(
      id: doc.id,
      tipo: (d['tipo'] ?? '').toString(),
      estado: (d['estado'] ?? 'pendiente').toString(),
      cancionId: (d['cancionId'] ?? '').toString(),
      cancionTitulo: (d['cancionTitulo'] ?? '').toString(),
      titulo: (d['titulo'] ?? '').toString(),
      autor: (d['autor'] ?? '').toString(),
      letraActual: (d['letraActual'] ?? '').toString(),
      letraSugerida: (d['letraSugerida'] ?? '').toString(),
      imagenNumerofoniaUrl: (d['imagenNumerofoniaUrl'] ?? '').toString(),
      audioUrl: (d['audioUrl'] ?? '').toString(),
      descripcion: (d['descripcion'] ?? '').toString(),
      usuarioId: (d['usuarioId'] ?? '').toString(),
      usuarioNombre: (d['usuarioNombre'] ?? '').toString(),
      fecha: (d['fecha'] as Timestamp?)?.toDate(),
    );
  }
}
