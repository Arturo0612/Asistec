import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/calendario_page_service.dart';

class CalendarioPage extends StatefulWidget {
  final String materia;
  final String grupo;
  final String rol;
  final String claseId;
  final String? alumnoId;

  const CalendarioPage({
    super.key,
    required this.materia,
    required this.grupo,
    required this.rol,
    required this.claseId,
    this.alumnoId,
  });

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  final AsistenciaService _asistenciaService = AsistenciaService();
  
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  DateTime _parseFecha(dynamic data) {
    if (data is Timestamp) return data.toDate();
    if (data is String) return DateTime.parse(data);
    return DateTime.now();
  }
  
  DateTime _normalizarFecha(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.rol.toLowerCase() == "maestro"
              ? "Alumnos - ${widget.materia}"
              : "${widget.materia} - Grupo ${widget.grupo}",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2A364E),
        iconTheme: const IconThemeData(color: Colors.white),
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
        child: widget.rol.toLowerCase() == "maestro"
            ? _buildMaestroView()
            : _buildEstudianteView(),
      ),
    );
  }
  // =========================================================
  // VISTA DEL MAESTRO
  // =========================================================
  Widget _buildMaestroView() {
    return StreamBuilder<QuerySnapshot>(
      stream: _asistenciaService.obtenerInscripcionesDeClase(widget.claseId),
      builder: (context, insSnap) {
        if (insSnap.hasError) return Center(child: Text("Error: ${insSnap.error}"));
        if (!insSnap.hasData) return const Center(child: CircularProgressIndicator());

        var idsAlumnos = insSnap.data!.docs.map((doc) => doc['estudianteId'].toString()).toSet();

        if (idsAlumnos.isEmpty) {
          return const Center(
            child: Text("No hay alumnos inscritos.", style: TextStyle(color: Colors.white, fontSize: 16)),
          );
        }

        return StreamBuilder<QuerySnapshot>(
          stream: _asistenciaService.obtenerEstudiantesPorIds(idsAlumnos.toList()),
          builder: (context, estSnap) {
            if (!estSnap.hasData) return const Center(child: CircularProgressIndicator());

            var alumnos = estSnap.data!.docs;
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: alumnos.length,
              itemBuilder: (context, index) {
                var alumno = alumnos[index];

                return StreamBuilder<QuerySnapshot>(
                  stream: _asistenciaService.obtenerAsistenciasDeAlumno(widget.claseId, alumno.id),
                  builder: (context, asistSnap) {
                    bool isLoading = !asistSnap.hasData;
                    int nAsistencias = isLoading ? 0 : asistSnap.data!.docs.length;

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CalendarioPage(
                                materia: widget.materia,
                                grupo: widget.grupo,
                                rol: "estudiante",
                                claseId: widget.claseId,
                                alumnoId: alumno.id,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.green.withOpacity(0.15),
                                child: const Icon(Icons.person, color: Colors.green, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      alumno['nombre'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Color(0xFF2A364E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    isLoading
                                        ? const Text("Cargando asistencias...", style: TextStyle(color: Colors.grey))
                                        : Text(
                                            "Asistencias: $nAsistencias",
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500
                                            ),
                                          ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  // =========================================================
  // VISTA DEL ALUMNO
  // =========================================================
  Widget _buildEstudianteView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: StreamBuilder<QuerySnapshot>(
        stream: _asistenciaService.obtenerSesionesDeClase(widget.claseId),
        builder: (context, sesionesSnap) {
          if (sesionesSnap.hasError) return Center(child: Text("Error: ${sesionesSnap.error}"));
          if (!sesionesSnap.hasData) return const Center(child: CircularProgressIndicator());

          var sesionesDocs = sesionesSnap.data!.docs;
          Set<DateTime> fechasSesiones = sesionesDocs
              .map((doc) => _normalizarFecha(_parseFecha(doc['fecha'])))
              .toSet();

          return StreamBuilder<QuerySnapshot>(
            stream: _asistenciaService.obtenerAsistenciasDeAlumno(widget.claseId, widget.alumnoId ?? ''),
            builder: (context, asistSnap) {
              if (!asistSnap.hasData) return const Center(child: CircularProgressIndicator());

              var asistenciasDocs = asistSnap.data!.docs;
              Set<DateTime> fechasAsistidas = asistenciasDocs
                  .map((doc) => _normalizarFecha(_parseFecha(doc['fecha'])))
                  .toSet();

              // Calcular faltas
              Set<DateTime> fechasFaltas = fechasSesiones.where((fechaSesion) {
                return !fechasAsistidas.any((fechaAsist) => isSameDay(fechaSesion, fechaAsist));
              }).toSet();

              return _buildCalendarioContenido(
                fechasAsistidas,
                fechasFaltas,
                fechasAsistidas.length,
                fechasFaltas.length,
                fechasSesiones.length,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCalendarioContenido(
    Set<DateTime> asistidas,
    Set<DateTime> faltas,
    int nAsistencias,
    int nFaltas,
    int nTotal,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Registro de Asistencia",
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15), 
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
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2026, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
            availableGestures: AvailableGestures.all,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                if (asistidas.any((d) => isSameDay(d, day))) {
                  return _indicadorDia(day, Colors.green);
                } 
                if (faltas.any((d) => isSameDay(d, day))) {
                    return _indicadorDia(day, Colors.redAccent);
                  }
                  return null;
                },
                todayBuilder: (context, day, focusedDay) {
                  if (asistidas.any((d) => isSameDay(d, day))) {
                    return _indicadorDia(day, Colors.green);
                  }
                  if (faltas.any((d) => isSameDay(d, day))) {
                    return _indicadorDia(day, Colors.redAccent);
                  }
                  
                  return _indicadorDia(day, Colors.blueGrey);
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        
        _tarjetaResumen("Asistencias", nAsistencias, Colors.green, Icons.check_circle_outline),
        _tarjetaResumen("Faltas", nFaltas, Colors.redAccent, Icons.cancel_outlined),
        _tarjetaResumen("Total de Clases", nTotal, Colors.blueAccent, Icons.calendar_today_outlined),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _indicadorDia(DateTime day, Color color) {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text('${day.day}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _tarjetaResumen(String titulo, int cantidad, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: Color(0xFF2A364E),
                    fontSize: 16, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
              Text(
                "$cantidad", 
                style: TextStyle(
                  color: color, 
                  fontSize: 22, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}