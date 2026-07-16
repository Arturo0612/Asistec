import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/asistencia_service.dart';

class AsistenciaView extends StatefulWidget {
  final String role;
  
  const AsistenciaView({super.key, required this.role});

  @override
  State<AsistenciaView> createState() => _AsistenciaViewState();
}

class _AsistenciaViewState extends State<AsistenciaView> {
  final AsistenciaService _asistenciaService = AsistenciaService();
  late String uid;
  bool isMaestro = false;

  // Variables para el Maestro
  List<ClaseAsistenciaInfo> _misClases = [];
  String? _claseSeleccionadaId;
  String? _sesionActivaId;
  bool _isLoadingClases = true;

  // Variables para el Alumno
  bool _isProcessingScan = false;

  @override
  void initState() {
    super.initState();
    uid = FirebaseAuth.instance.currentUser!.uid;
    isMaestro = widget.role.toLowerCase() == "maestro";

    if (isMaestro) {
      _cargarClasesMaestro();
    }
  }

  Future<void> _cargarClasesMaestro() async {
    final clases = await _asistenciaService.obtenerClasesMaestro(uid);
    if (mounted) {
      setState(() {
        _misClases = clases;
        _isLoadingClases = false;
        if (_misClases.isNotEmpty) {
          _claseSeleccionadaId = _misClases.first.id;
        }
      });
    }
  }

  // =========================================================
  // VISTA DEL MAESTRO
  // =========================================================
  Widget _buildMaestroView() {
    if (_isLoadingClases) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    if (_misClases.isEmpty) {
      return const Center(
        child: Text("No tienes clases asignadas.", style: TextStyle(color: Colors.white70, fontSize: 16)),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Generar Asistencia",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            "Selecciona la materia:",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 10),
          
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _claseSeleccionadaId,
                dropdownColor: const Color(0xFF28324B),
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                items: _misClases.map((clase) {
                  return DropdownMenuItem<String>(
                    value: clase.id,
                    child: Text("${clase.nombre} (Gpo. ${clase.grupo})"),
                  );
                }).toList(),
                onChanged: _sesionActivaId != null 
                    ? null 
                    : (value) {
                        setState(() {
                          _claseSeleccionadaId = value;
                        });
                      },
              ),
            ),
          ),
          
          const SizedBox(height: 40),

          // Botón / QR
          Center(
            child: _sesionActivaId == null
                ? ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF637BB9),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    icon: const Icon(Icons.qr_code, color: Colors.white),
                    label: const Text("Generar Código QR", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    onPressed: () async {
                      if (_claseSeleccionadaId != null) {
                        String id = await _asistenciaService.iniciarSesionAsistencia(_claseSeleccionadaId!);
                        setState(() {
                          _sesionActivaId = id;
                        });
                      }
                    },
                  )
                : Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white, 
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                        ),
                        child: QrImageView(
                          data: _sesionActivaId!,
                          version: QrVersions.auto,
                          size: 250.0,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent.withOpacity(0.8),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        icon: const Icon(Icons.close, color: Colors.white),
                        label: const Text("Cerrar Asistencia", style: TextStyle(color: Colors.white, fontSize: 16)),
                        onPressed: () async {
                          await _asistenciaService.cerrarSesionAsistencia(_sesionActivaId!);
                          setState(() {
                            _sesionActivaId = null;
                          });
                          if(context.mounted){
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Asistencia cerrada.")));
                          }
                        },
                      )
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // VISTA DEL ALUMNO
  // =========================================================
  Widget _buildAlumnoView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Registrar Asistencia",
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          "Enfoca el código QR proyectado por tu profesor.",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 20),
        
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF637BB9), width: 3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                children: [
                  MobileScanner(
                    onDetect: (capture) async {
                      if (_isProcessingScan) return;

                      final List<Barcode> barcodes = capture.barcodes;
                      if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                        setState(() { _isProcessingScan = true; });

                        String qrData = barcodes.first.rawValue!;
                        String resultado = await _asistenciaService.registrarAsistenciaAlumno(
                          sesionId: qrData,
                          estudianteId: uid,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(resultado, style: const TextStyle(fontWeight: FontWeight.bold)),
                              backgroundColor: resultado.contains("exitosamente") ? Colors.green.shade700 : Colors.redAccent,
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        }

                        // Pausa de 3 segundos para escanear
                        await Future.delayed(const Duration(seconds: 3));
                        if(mounted) setState(() { _isProcessingScan = false; });
                      }
                    },
                  ),
                  if (_isProcessingScan)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: CircularProgressIndicator(color: Color(0xFF637BB9)),
                      ),
                    ),
                  
                  Center(
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: isMaestro ? _buildMaestroView() : _buildAlumnoView(),
    );
  }
}