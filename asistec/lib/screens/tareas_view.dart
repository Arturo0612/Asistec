import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/tareas_service.dart';

class TareasView extends StatefulWidget {
  final String role;
  final String? filtroMateria;   
  final String? filtroClaseId;   

  const TareasView({
    super.key,
    required this.role,
    this.filtroMateria,
    this.filtroClaseId,
  });

  @override
  State<TareasView> createState() => _TareasViewState();
}

class _TareasViewState extends State<TareasView> {
  final TareasService _tareasService = TareasService();
  late Future<List<dynamic>> _clasesFuture;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if (widget.role.toLowerCase() == "maestro") {
      _clasesFuture = _tareasService.obtenerClasesMaestroInfo(uid);
    } else {
      _clasesFuture = _tareasService.obtenerClasesAlumno(uid);
    }
  }

  String _formatearFecha(DateTime fecha) {
    final hoy = DateTime.now();
    final diferencia = DateTime(fecha.year, fecha.month, fecha.day)
        .difference(DateTime(hoy.year, hoy.month, hoy.day))
        .inDays;

    if (diferencia == 0) return 'Vence Hoy';
    if (diferencia == 1) return 'Vence Mañana';
    if (diferencia < 0) return 'Vencida';

    String dia = fecha.day.toString().padLeft(2, '0');
    String mes = fecha.month.toString().padLeft(2, '0');
    return 'Vence $dia/$mes/${fecha.year}';
  }

  // =========================================================
  // PANTALLA COMPLETA DE DETALLES
  // =========================================================
  void _navigateToDetails(Map<String, dynamic> data, String materiaInfo, String fechaFormateada, bool esUrgente) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E293B), Color(0xFF28324B)],
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: esUrgente ? Colors.red.withOpacity(0.2) : Colors.white10,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              materiaInfo.toUpperCase(),
                              style: TextStyle(
                                color: esUrgente ? Colors.red[200] : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            data["titulo"] ?? "Sin título",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 25),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.event_available, color: esUrgente ? Colors.redAccent : Colors.white54, size: 28),
                                const SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("FECHA DE ENTREGA",
                                        style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600)),
                                    Text(fechaFormateada,
                                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),
                          const Text("Instrucciones de la tarea",
                              style: TextStyle(color: Colors.white54, fontSize: 15, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 12),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Text(
                                data["descripcion"] ?? "Sin descripción adicional.",
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 17,
                                    height: 1.7,
                                    fontWeight: FontWeight.w300),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // DIALOGO PARA AGREGAR TAREAS
  // =========================================================
  Future<void> _showAddTaskDialog(List<dynamic> clases) async {
    String title = "";
    String description = "";
    DateTime dueDate = DateTime.now().add(const Duration(days: 1));

    dynamic selectedClase = widget.filtroClaseId != null
        ? clases.cast<dynamic>().firstWhere(
            (c) => c.id == widget.filtroClaseId,
            orElse: () => clases.isNotEmpty ? clases.first : null,
          )
        : clases.isNotEmpty
            ? clases.first
            : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Nueva Tarea"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(labelText: "Título"),
                      onChanged: (v) => title = v,
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: "Descripción detallada",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (v) => description = v,
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text("Vencimiento: ${dueDate.day}/${dueDate.month}/${dueDate.year}"),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setDialogState(() => dueDate = picked);
                      },
                    ),
                    
                    
                    if (clases.isNotEmpty && widget.filtroClaseId == null)
                      DropdownButtonFormField<dynamic>(
                        value: selectedClase,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Seleccionar Clase"),
                        items: clases.map((clase) {
                          return DropdownMenuItem(
                            value: clase,
                            child: Text("${clase.nombre} - Grupo ${clase.grupo}"),
                          );
                        }).toList(),
                        onChanged: (v) => setDialogState(() => selectedClase = v),
                      ),
                    
                    
                    if (widget.filtroClaseId != null && selectedClase != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.class_, size: 18, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              "${selectedClase.nombre} - Grupo ${selectedClase.grupo}",
                              style: const TextStyle(color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancelar")),
                ElevatedButton(
                  onPressed: () async {
                    if (title.isNotEmpty && selectedClase != null) {
                      await _tareasService.crearTarea(
                        titulo: title,
                        descripcion: description,
                        fechaVencimiento: dueDate,
                        claseId: selectedClase.id,
                      );
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text("Publicar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _clasesFuture,
      builder: (context, futureSnapshot) {
        if (futureSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final clasesRaw = futureSnapshot.data ?? [];
        if (clasesRaw.isEmpty) {
          return const Center(child: Text("No hay clases asignadas.", style: TextStyle(color: Colors.white)));
        }

        final List<String> clasesIds = clasesRaw.map((e) => e.id as String).toList();

        return StreamBuilder<QuerySnapshot>(
          stream: _tareasService.obtenerTareasPorClases(clasesIds),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            var docs = snapshot.data?.docs ?? [];

            
            if (widget.filtroClaseId != null) {
              docs = docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data["claseId"] == widget.filtroClaseId;
              }).toList();
            }

            docs.sort((a, b) {
              final fechaA = ((a.data() as Map<String, dynamic>)["fechaVencimiento"] as Timestamp).toDate();
              final fechaB = ((b.data() as Map<String, dynamic>)["fechaVencimiento"] as Timestamp).toDate();
              return fechaA.compareTo(fechaB);
            });

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.filtroMateria == null ? 'Tareas Pendientes' : 'Tareas de ${widget.filtroMateria}',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  if (widget.role.toLowerCase() == "maestro") ...[
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddTaskDialog(clasesRaw),
                        icon: const Icon(Icons.add),
                        label: const Text("Nueva Tarea"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.1),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Expanded(
                    child: docs.isEmpty
                        ? const Center(child: Text("No hay tareas", style: TextStyle(color: Colors.white54)))
                        : ListView.builder(
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data = docs[index].data() as Map<String, dynamic>;
                              final fecha = (data["fechaVencimiento"] as Timestamp).toDate();
                              final esUrgente = fecha.difference(DateTime.now()).inDays <= 0;

                              String infoMateria = "Materia";
                              try {
                                final info = clasesRaw.firstWhere((c) => c.id == data["claseId"]);
                                infoMateria = "${info.nombre} - Grupo ${info.grupo}";
                              } catch (_) {}

                              return _taskItem(
                                data: data,
                                tareaId: docs[index].id,
                                materiaInfo: infoMateria,
                                fechaStr: _formatearFecha(fecha),
                                urgente: esUrgente,
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _taskItem({
    required Map<String, dynamic> data,
    required String tareaId,
    required String materiaInfo,
    required String fechaStr,
    required bool urgente,
  }) {
    final Color avatarColor = urgente ? Colors.redAccent : Colors.orangeAccent;
    final IconData icon = urgente ? Icons.assignment_late : Icons.assignment;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _navigateToDetails(data, materiaInfo, fechaStr, urgente),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: avatarColor.withOpacity(0.15),
                  child: Icon(icon, color: avatarColor, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data["titulo"] ?? "Sin título",
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        materiaInfo.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            urgente ? Icons.access_time : Icons.calendar_today,
                            color: urgente ? Colors.redAccent : Colors.grey.shade600,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            fechaStr,
                            style: TextStyle(
                              color: urgente ? Colors.redAccent : Colors.grey.shade600,
                              fontSize: 13,
                              fontWeight: urgente ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (widget.role.toLowerCase() == "maestro")
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent, size: 24),
                    onPressed: () => _tareasService.eliminarTarea(tareaId),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}