import 'package:flutter/material.dart';
import 'tareas_view.dart';
import 'calendario_page.dart';
import 'recursos_screen.dart';
import 'temario_screen.dart';

class MateriaDetailScreen extends StatelessWidget {
  final String nombreMateria;
  final String grupo;
  final String role;
  final String claseId;

  const MateriaDetailScreen({
    super.key,
    required this.nombreMateria,
    required this.grupo,
    required this.role,
    required this.claseId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A364E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          "$nombreMateria - Grupo $grupo",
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildListItem(
                  context: context,
                  icon: Icons.assignment,
                  avatarColor: Colors.orangeAccent,
                  title: "Tareas",
                  subtitle: "Ver y gestionar tareas asignadas",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TareasFiltradasScreen(
                          role: role,
                          filtroMateria: nombreMateria,
                          filtroClaseId: claseId,
                          grupo: grupo,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _buildListItem(
                  context: context,
                  icon: Icons.book,
                  avatarColor: Colors.blueAccent,
                  title: "Temario",
                  subtitle: "Consultar el contenido de la materia",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TemarioScreen(
                          materia: nombreMateria,
                          grupo: grupo,
                          rol: role,
                          claseId: claseId,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _buildListItem(
                  context: context,
                  icon: Icons.folder_shared,
                  avatarColor: Colors.purpleAccent,
                  title: "Recursos",
                  subtitle: "Material de apoyo y archivos",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecursosScreen(
                          materia: nombreMateria,
                          grupo: grupo,
                          rol: role,
                          claseId: claseId,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _buildListItem(
                  context: context,
                  icon: Icons.check_circle_outline,
                  avatarColor: Colors.green,
                  title: "Asistencia",
                  subtitle: "Registro y control de asistencias",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CalendarioPage(
                          materia: nombreMateria,
                          grupo: grupo,
                          rol: role,
                          claseId: claseId,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListItem({
    required BuildContext context,
    required IconData icon,
    required Color avatarColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 160,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: avatarColor.withOpacity(0.15),
                  child: Icon(icon, color: avatarColor, size: 38),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TareasFiltradasScreen extends StatelessWidget {
  final String role;
  final String filtroMateria;
  final String filtroClaseId;
  final String grupo;

  const TareasFiltradasScreen({
    super.key,
    required this.role,
    required this.filtroMateria,
    required this.filtroClaseId,
    required this.grupo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$filtroMateria - Gpo $grupo",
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
        child: TareasView(
          role: role,
          filtroMateria: filtroMateria,
          filtroClaseId: filtroClaseId,
        ),
      ),
    );
  }
}