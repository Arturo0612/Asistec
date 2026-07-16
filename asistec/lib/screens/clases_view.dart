import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/clases_service.dart';
import 'materia_detail_screen.dart';

class ClasesView extends StatefulWidget {
  final String role;

  const ClasesView({super.key, required this.role});

  @override
  State<ClasesView> createState() => _ClasesViewState();
}

class _ClasesViewState extends State<ClasesView> {
  final ClasesService _clasesService = ClasesService();
  late String uid;
  Future<List<String>>? _alumnoClasesFuture;

  final List<Color> _cardColors = const [
    Color(0xFF637BB9),
    Color(0xFF547DA9),
    Color(0xFF6B6396),
  ];

  // Lista de horas disponibles
  final List<String> _horasDisponibles = [
    'M1', 'M2', 'M3', 'M4', 'M5', 'M6',
    'V1', 'V2', 'V3', 'V4', 'V5', 'V6',
    'N1', 'N2', 'N3', 'N4', 'N5', 'N6'
  ];

  @override
  void initState() {
    super.initState();
    uid = FirebaseAuth.instance.currentUser!.uid;
    if (widget.role.toLowerCase() != "maestro") {
      _alumnoClasesFuture = _clasesService.obtenerIdsClasesAlumno(uid);
    }
  }

  // =========================================================
  // CREAR NUEVA CLASE 
  // =========================================================
  Future<void> _showAddClassDialog() async {
    String nombre = "";
    String? horarioSeleccionado;
    String grupo = ""; 

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF28324B),
          title: const Text("Crear Nueva Clase", style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Nombre de la materia",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => nombre = v,
                ),
                const SizedBox(height: 15),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Grupo",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  keyboardType: TextInputType.number,
                  // Permite solo números
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (v) => grupo = v,
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: horarioSeleccionado,
                  dropdownColor: const Color(0xFF28324B),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Horario",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  
                  items: _horasDisponibles.map<DropdownMenuItem<String>>((String hora) {
                    return DropdownMenuItem<String>(
                      value: hora,
                      child: Text(hora),
                    );
                  }).toList(),
                  onChanged: (v) => horarioSeleccionado = v,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF637BB9)),
              onPressed: () async {
                if (nombre.isNotEmpty && horarioSeleccionado != null && grupo.isNotEmpty) {
                  await _clasesService.crearClase(
                    nombre: nombre,
                    grupo: grupo,
                    horario: horarioSeleccionado!,
                    maestroId: uid, 
                  );
                  if (context.mounted) Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Por favor, llena todos los campos."))
                  );
                }
              },
              child: const Text("Crear Clase", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // GESTIÓN DE ALUMNOS
  // =========================================================
  void _showStudentsManagement(String claseId, String claseNombre) {
    final TextEditingController emailController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      useSafeArea: true, 
      backgroundColor: const Color(0xFF28324B),
      builder: (context) {
        return SizedBox(
          width: double.infinity,
          height: double.infinity, 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text("Alumnos en: $claseNombre", 
                           style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Correo del alumno",
                              hintStyle: const TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: Colors.white10,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF637BB9),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
                          ),
                          onPressed: () async {
                            if (emailController.text.isNotEmpty) {
                              String resultado = await _clasesService.inscribirEstudiantePorCorreo(emailController.text.trim(), claseId);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resultado)));
                              }
                              emailController.clear();
                            }
                          },
                          child: const Text("Añadir", style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
                    const SizedBox(height: 25),
                    const Text("Lista de Inscritos", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _clasesService.obtenerInscripcionesDeClase(claseId),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.redAccent)));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text("No hay alumnos inscritos.", style: TextStyle(color: Colors.white54)));
                      }

                      final docs = snapshot.data!.docs;
                      
                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          final estudianteId = data['estudianteId'] as String;
                          final inscripcionId = docs[index].id;

                          return FutureBuilder<String>(
                            future: _clasesService.obtenerNombreEstudiante(estudianteId),
                            builder: (context, nameSnapshot) {
                              if (nameSnapshot.connectionState == ConnectionState.waiting) {
                                return const ListTile(title: Text("Cargando...", style: TextStyle(color: Colors.white54)));
                              }
                              
                              String nombreAlumno = nameSnapshot.data ?? "Usuario Desconocido";
                              String inicial = nombreAlumno.isNotEmpty ? nombreAlumno[0].toUpperCase() : "?";

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.white10,
                                  child: Text(inicial, style: const TextStyle(color: Colors.white)),
                                ),
                                title: Text(nombreAlumno, style: const TextStyle(color: Colors.white)),
                                subtitle: const Text("Alumno", style: TextStyle(color: Colors.white54, fontSize: 12)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                                  onPressed: () async {
                                    await _clasesService.eliminarInscripcion(estudianteId, inscripcionId);
                                  },
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // INTERFAZ PRINCIPAL
  // =========================================================
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mis Clases',
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          
          if (widget.role.toLowerCase() == "maestro")
            Center(
              child: ElevatedButton.icon(
                onPressed: _showAddClassDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Nueva Clase"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.15),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          
          const SizedBox(height: 20),
          Expanded(
            child: _buildClassesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildClassesList() {
    if (widget.role.toLowerCase() == "maestro") {
      return StreamBuilder<QuerySnapshot>(
        stream: _clasesService.obtenerClasesMaestroStream(uid),
        builder: _buildStreamResult,
      );
    } else {
      return FutureBuilder<List<String>>(
        future: _alumnoClasesFuture,
        builder: (context, futureSnapshot) {
          if (futureSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final clasesIds = futureSnapshot.data ?? [];
          if (clasesIds.isEmpty) {
            return const Center(
              child: Text("No estás inscrito en ninguna clase.", style: TextStyle(color: Colors.white54, fontSize: 16)),
            );
          }
          return StreamBuilder<QuerySnapshot>(
            stream: _clasesService.obtenerClasesPorIdsStream(clasesIds),
            builder: _buildStreamResult,
          );
        },
      );
    }
  }

  Widget _buildStreamResult(BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return const Center(
        child: Text("No hay clases registradas.", style: TextStyle(color: Colors.white54, fontSize: 16)),
      );
    }

    final docs = snapshot.data!.docs;

    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        final colorIndex = index % _cardColors.length;

        return _card(
          context: context,
          claseId: docs[index].id,
          data: data,
          color: _cardColors[colorIndex],
        );
      },
    );
  }
  // =========================================================
  // TARJETA DE LA CLASE 
  // =========================================================
  Widget _card({
    required BuildContext context,
    required String claseId,
    required Map<String, dynamic> data,
    required Color color,
  }) {
    final String nombre = data["nombre"] ?? "Sin nombre";
    final String grupo = data["grupo"]?.toString() ?? "Sin asignar";
    final String horario = data["horario"] ?? "Sin horario";
    final String maestroIdDoc = data["maestroId"] ?? "";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MateriaDetailScreen(
              nombreMateria: nombre,
              grupo: grupo,
              role: widget.role,
              claseId: claseId,              
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    nombre,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    softWrap: true,
                  ),
                ),
                if (widget.role.toLowerCase() == "maestro")
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, color: Colors.white),
                    onSelected: (value) async {
                      if (value == 'estudiantes') {
                        _showStudentsManagement(claseId, nombre);
                      } else if (value == 'eliminar') {
                        await _clasesService.eliminarClase(claseId);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'estudiantes',
                        child: Text('Gestionar Estudiantes'),
                      ),
                      const PopupMenuItem(
                        value: 'eliminar',
                        child: Text('Eliminar Clase', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
              ],
            ),
            
            const SizedBox(height: 4),
            Text(
              "Grupo $grupo",
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            
            FutureBuilder<String>(
              future: _clasesService.obtenerNombreUsuario(maestroIdDoc),
              builder: (context, snapshot) {
                String nombreProfesor = snapshot.data ?? "Cargando...";
                if (snapshot.connectionState == ConnectionState.waiting) {
                  nombreProfesor = "Cargando...";
                }
                return Text(
                  nombreProfesor,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                );
              },
            ),

            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.white70, size: 16),
                const SizedBox(width: 8),
                Text(
                  horario,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}