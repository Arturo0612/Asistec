import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/agenda_service.dart';


class Event {
  final String id;
  final String title;
  final String type;
  final String claseId;

  Event({
    required this.id,
    required this.title,
    required this.type,
    required this.claseId,
  });
}

class AgendaScreen extends StatefulWidget {
  final bool isTeacher;
  const AgendaScreen({Key? key, required this.isTeacher}) : super(key: key);

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  final AgendaService agendaService = AgendaService();
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  late Future<List<dynamic>> _clasesFuture;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if (widget.isTeacher) {
      _clasesFuture = agendaService.obtenerClasesMaestroInfo(uid);
    } else {
      _clasesFuture = agendaService.obtenerClasesAlumno(uid);
    }
  }

  List<Event> _getEventsForDay(DateTime day, List<QueryDocumentSnapshot> docs) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;

      final fecha = (data["fechaEvento"] as Timestamp).toDate().toLocal();
      return fecha.year == day.year &&
          fecha.month == day.month &&
          fecha.day == day.day;
    }).map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Event(
        id: doc.id,
        title: data["titulo"] ?? "Sin título",
        type: data["tipo"] ?? "Tarea", 
        claseId: data["claseId"] ?? "", 
      );
    }).toList();
  }

  Future<void> _showAddDialog(List<dynamic> clases) async {
    String title = "";
    String type = "Tarea";
    dynamic selectedClase = clases.isNotEmpty ? clases.first : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Agregar Actividad"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: "Título"),
                    onChanged: (v) => title = v,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: type,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: "Tipo"),
                    items: ["Clase", "Tarea", "Examen"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => type = v!),
                  ),
                  const SizedBox(height: 8),
                  if (clases.isNotEmpty)
                    DropdownButtonFormField<dynamic>(
                      value: selectedClase,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Asignar a Clase"),
                      items: clases.map((clase) {
                        final text = (clase is ClaseInfo) 
                            ? "${clase.nombre}, Gpo ${clase.grupo}" 
                            : clase.toString();
                        return DropdownMenuItem(value: clase, child: Text(text));
                      }).toList(),
                      onChanged: (v) => setDialogState(() => selectedClase = v),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar"),
                ),
                TextButton(
                  onPressed: () async {
                    if (title.isNotEmpty && selectedClase != null) {
                      final uid = FirebaseAuth.instance.currentUser!.uid;
                      await agendaService.crearEvento(
                        titulo: title,
                        tipoEvento: type,
                        fecha: _selectedDay,
                        maestroUid: uid,
                        claseId: selectedClase is ClaseInfo ? selectedClase.id : selectedClase.toString(),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Guardar"),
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
          return const Center(child: Text("No hay clases asignadas.",
          style: TextStyle(color: Colors.white, fontSize: 16)));
        }

        final List<String> clasesIds = clasesRaw
            .map((e) => (e is ClaseInfo) ? e.id : e.toString())
            .toList();

        return StreamBuilder<QuerySnapshot>(
          stream: agendaService.obtenerEventosPorClases(clasesIds),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            final docs = snapshot.data!.docs;
            final selectedEvents = _getEventsForDay(_selectedDay, docs);

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        )
                      ],
                    ),
                    child: TableCalendar(
                      locale: 'es_ES',
                      focusedDay: _focusedDay,
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: (sel, foc) {
                        setState(() {
                          _selectedDay = sel;
                          _focusedDay = foc;
                        });
                      },
                      eventLoader: (day) => _getEventsForDay(day, docs),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (widget.isTeacher)
                    ElevatedButton.icon(
                      onPressed: () => _showAddDialog(clasesRaw),
                      icon: const Icon(Icons.add),
                      label: const Text("Agregar Evento"),
                    ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: selectedEvents.isEmpty
                        ? const Center(
                            child: Text(
                              "No hay eventos",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            itemCount: selectedEvents.length,
                            itemBuilder: (c, i) {
                              final event = selectedEvents[i];
                              String subInfo = "Materia no identificada";
                              try {
                                final infoClase = clasesRaw.firstWhere(
                                  (element) => element.id == event.claseId
                                );
                                subInfo = "${infoClase.nombre} - Gpo ${infoClase.grupo}";
                              } catch (e) {
                                subInfo = "Clase: ${event.claseId}";
                              }

                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getColorByType(event.type),
                                    child: Icon(_getIconByType(event.type), color: Colors.white, size: 18),
                                  ),
                                  title: Text(
                                    event.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text("${event.type} • $subInfo"),
                                  trailing: widget.isTeacher
                                      ? IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => agendaService.eliminarEvento(event.id),
                                        )
                                      : null,
                                ),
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

  
  Color _getColorByType(String type) {
    switch (type) {
      case "Examen": return Colors.redAccent;
      case "Tarea": return Colors.orangeAccent;
      default: return Colors.blueAccent;
    }
  }

  IconData _getIconByType(String type) {
    switch (type) {
      case "Examen": return Icons.assignment_late;
      case "Tarea": return Icons.assignment;
      default: return Icons.school;
    }
  }
}