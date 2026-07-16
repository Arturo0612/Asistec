import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/temario_service.dart';
 
class TemarioScreen extends StatefulWidget {
  final String materia;
  final String grupo;
  final String rol;
  final String claseId;
 
  const TemarioScreen({
    super.key,
    required this.materia,
    required this.grupo,
    required this.rol,
    required this.claseId,
  });
 
  @override
  State<TemarioScreen> createState() => _TemarioScreenState();
}
 
class _TemarioScreenState extends State<TemarioScreen> {
  final TemarioService _service = TemarioService();
  final TextEditingController tituloController = TextEditingController();
 
  DateTime? fechaSeleccionada;
  bool guardando = false;
 
  @override
  void dispose() {
    tituloController.dispose();
    super.dispose();
  }
 
  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      initialDate: fechaSeleccionada ?? DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Colors.white,
            onPrimary: Color(0xFF1E293B),
            surface: Color(0xFF2A364E),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (fecha != null) setState(() => fechaSeleccionada = fecha);
  }
 
  Future<void> guardarTema() async {
    if (tituloController.text.trim().isEmpty) {
      _showSnack("Escribe un título");
      return;
    }
    if (fechaSeleccionada == null) {
      _showSnack("Selecciona una fecha");
      return;
    }
    try {
      setState(() => guardando = true);
      await _service.agregarTema(
        claseId: widget.claseId,
        titulo: tituloController.text.trim(),
        fecha: fechaSeleccionada!,
      );
      tituloController.clear();
      setState(() => fechaSeleccionada = null);
      _showSnack("Tema agregado correctamente");
    } catch (e) {
      _showSnack("Error al guardar: $e");
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }
 
  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF2A364E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    final bool esMaestro = widget.rol.toLowerCase() == "maestro";
 
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A364E),
        title: Text(
          widget.materia,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6A85B6), Color(0xFF465298)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          physics: const BouncingScrollPhysics(),
          children: [
            // Encabezado
            const Text(
              'Plan de Estudios',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'GESTIÓN DE TEMARIO',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
 
            // Formulario (solo maestro)
            if (esMaestro) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  
                  color: const Color(0xFF2A364E),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                    const Text(
                      'NUEVO TEMA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
 
                    // =========================================================
                    // INPUT TÍTULO
                    // =========================================================
                    TextField(
                      controller: tituloController,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Ej. Introducción a la Termodinámica',
                        hintStyle: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13),
                        prefixIcon: const Icon(Icons.menu_book_rounded,
                            color: Colors.white60, size: 18),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Colors.white54),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Colors.white),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 16),
 
                    // =========================================================
                    // ETIQUETA DÍA DE LA CLASE
                    // =========================================================
                    const Text(
                      'DÍA DE LA CLASE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
 
                    // =========================================================
                    // SELECTOR FECHA
                    // =========================================================
                    GestureDetector(
                      onTap: seleccionarFecha,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white54),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: Colors.white60, size: 16),
                            const SizedBox(width: 10),
                            Text(
                              fechaSeleccionada == null
                                  ? 'Seleccionar fecha'
                                  : DateFormat('EEEE, dd MMM yyyy', 'es')
                                      .format(fechaSeleccionada!),
                              style: TextStyle(
                                color: fechaSeleccionada == null
                                    ? Colors.white60
                                    : Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
 
                    // =========================================================
                    // BOTÓN AÑADIR
                    // =========================================================
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: guardando ? null : guardarTema,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF2A364E),
                          disabledBackgroundColor:
                              Colors.white.withOpacity(0.5),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: guardando
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF2A364E),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_rounded, size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    '+ Añadir al Temario',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],

            // =========================================================
            // LISTA DE TEMAS
            // =========================================================
            StreamBuilder<QuerySnapshot>(
              stream: _service.obtenerTemario(widget.claseId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.white70)),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }
 
                final docs = snapshot.data?.docs ?? [];
 
                if (docs.isEmpty) {
                  return Column(
                    children: [
                      const SizedBox(height: 40),
                      Icon(Icons.menu_book_rounded,
                          color: Colors.white24, size: 56),
                      const SizedBox(height: 16),
                      const Text(
                        'No hay temas registrados',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ],
                  );
                }
 
                return Column(
                  children: docs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final doc = entry.value;
                    final data = doc.data() as Map<String, dynamic>;
                    final dynamic fechaRaw = data['fecha'];
                    DateTime fecha;
                    if (fechaRaw is Timestamp) {
                      fecha = fechaRaw.toDate();
                    } else if (fechaRaw is DateTime) {
                      fecha = fechaRaw;
                    } else {
                      fecha = DateTime.now();
                    }
                    return _temaItem(
                      data: data,
                      docId: doc.id,
                      fecha: fecha,
                      numero: index + 1,
                      esMaestro: esMaestro,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _temaItem({
    required Map<String, dynamic> data,
    required String docId,
    required DateTime fecha,
    required int numero,
    required bool esMaestro,
  }) {
    final bool esHoy = DateUtils.isSameDay(fecha, DateTime.now());
    final bool esPasado = fecha.isBefore(
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
    );
    final String fechaStr =
        DateFormat('EEEE, d MMM yyyy', 'es').format(fecha);
 
    final Color accentColor = esHoy
        ? const Color(0xFFC0152A)
        : esPasado
            ? Colors.blueGrey
            : Colors.blueAccent;
 
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: accentColor.withOpacity(0.15),
                child: Text(
                  '$numero',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['titulo'] ?? 'Sin título',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: esHoy
                              ? const Color(0xFFC0152A)
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            esHoy ? 'Hoy · $fechaStr' : fechaStr,
                            style: TextStyle(
                              color: esHoy
                                  ? const Color(0xFFC0152A)
                                  : Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: esHoy
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (esHoy) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC0152A).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'CLASE HOY',
                          style: TextStyle(
                            color: Color(0xFFC0152A),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (esMaestro)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 22),
                  onPressed: () async => await _service.eliminarTema(docId),
                ),
            ],
          ),
        ),
      ),
    );
  }
}