import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/recursos_service.dart';

class RecursosScreen extends StatefulWidget {
  final String materia;
  final String grupo;
  final String rol;
  final String claseId;

  const RecursosScreen({
    super.key,
    required this.materia,
    required this.grupo,
    required this.rol,
    required this.claseId,
  });

  @override
  State<RecursosScreen> createState() => _RecursosScreenState();
}

class _RecursosScreenState extends State<RecursosScreen> {
  final RecursosService _service = RecursosService();

  bool get _esMaestro => widget.rol.toLowerCase() == 'maestro';

  // =========================================================
  // AGREGAR LINKS
  // =========================================================
  Future<void> _mostrarDialogoLink() async {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF28324B),
        title: const Text('Agregar Link',
            style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _campo(tituloCtrl, 'Título'),
              const SizedBox(height: 12),
              _campo(descCtrl, 'Descripción (opcional)'),
              const SizedBox(height: 12),
              _campo(urlCtrl, 'URL (ej. www.youtube.com...)'),
              const SizedBox(height: 8),
              const Text(
                'Puedes pegar links de Google Drive, YouTube, o cualquier sitio web.',
                style: TextStyle(color: Colors.white54, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF637BB9)),
            onPressed: () async {
              final titulo = tituloCtrl.text.trim();
              final url = urlCtrl.text.trim();
              if (titulo.isEmpty || url.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('El título y la URL son obligatorios.')),
                );
                return;
              }
              Navigator.pop(ctx);
              try {
                await _service.agregarLink(
                  claseId: widget.claseId,
                  titulo: titulo,
                  descripcion: descCtrl.text.trim(),
                  url: url,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Link agregado correctamente.')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al agregar: $e')),
                  );
                }
              }
            },
            child: const Text('Agregar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  // ABRIR URL
  Future<void> _abrirUrl(String url) async {
    String finalUrl = url.trim();

    if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
      finalUrl = 'https://$finalUrl';
    }

    final uri = Uri.tryParse(finalUrl);
    
    if (uri == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La URL proporcionada no es válida.')),
        );
      }
      return;
    }
    
    // Los links se abren en un navegador externo
    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, 
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el enlace. Verifica la URL.')),
        );
      }
    }
  }

  // =========================================================
  // ELIMINAR RECURSOS
  // =========================================================
  Future<void> _confirmarEliminar(ItemRecurso item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF28324B),
        title: const Text('Eliminar',
            style: TextStyle(color: Colors.white)),
        content: Text('¿Eliminar "${item.titulo}"?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) await _service.eliminarItem(item);
  }

  Widget _campo(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  IconData _iconoPorTipo(TipoRecurso tipo) {
    switch (tipo) {
      case TipoRecurso.pdf:
        return Icons.picture_as_pdf;
      case TipoRecurso.doc:
        return Icons.description;
      case TipoRecurso.link:
        return Icons.link;
    }
  }

  Color _colorPorTipo(TipoRecurso tipo) {
    switch (tipo) {
      case TipoRecurso.pdf:
        return Colors.redAccent;
      case TipoRecurso.doc:
        return Colors.blueAccent;
      case TipoRecurso.link:
        return Colors.purpleAccent;
    }
  }

  String _etiquetaPorTipo(TipoRecurso tipo) {
    switch (tipo) {
      case TipoRecurso.pdf:
        return 'PDF';
      case TipoRecurso.doc:
        return 'DOC';
      case TipoRecurso.link:
        return 'Enlace';
    }
  }

 
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A364E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          '${widget.materia} - Grupo ${widget.grupo}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF647EB1), Color(0xFF4C5C9E)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recursos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _esMaestro
                        ? 'Agrega links de materiales para la clase.'
                        : 'Consulta los materiales de la clase.',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            // Lista
            Expanded(
              child: StreamBuilder<List<ItemRecurso>>(
                stream: _service.obtenerRecursos(widget.claseId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Colors.white));
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}',
                          style:
                              const TextStyle(color: Colors.redAccent)),
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.folder_open_outlined,
                              color: Colors.white38, size: 60),
                          const SizedBox(height: 12),
                          Text(
                            _esMaestro
                                ? 'No hay recursos aún.\nUsa el botón de abajo para agregar un link.'
                                : 'El maestro no ha subido recursos aún.',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildCard(items[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: _esMaestro
          ? FloatingActionButton.extended(
              heroTag: 'fab_link',
              onPressed: _mostrarDialogoLink,
              backgroundColor: const Color(0xFF2A364E),
              icon: const Icon(Icons.add_link, color: Colors.white),
              label: const Text('Agregar Link',
                  style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }

  // =========================================================
  // TARJETA DE RECURSO 
  // =========================================================
  Widget _buildCard(ItemRecurso item) {
    final color = _colorPorTipo(item.tipo);
    final icon = _iconoPorTipo(item.tipo);
    final etiqueta = _etiquetaPorTipo(item.tipo);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _abrirUrl(item.url),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.titulo,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            etiqueta,
                            style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    if (item.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.descripcion,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Agregado el ${_formatDate(item.fechaSubida)}',
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.open_in_new,
                    color: Colors.blueAccent),
                onPressed: () => _abrirUrl(item.url),
                tooltip: 'Abrir enlace',
              ),
              if (_esMaestro)
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  onPressed: () => _confirmarEliminar(item),
                  tooltip: 'Eliminar',
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }
}