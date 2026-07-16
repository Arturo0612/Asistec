import 'package:flutter/material.dart';
import '../services/user_service.dart';
import 'clases_view.dart';
import 'profile_screen.dart';
import 'agenda_screen.dart';
import 'tareas_view.dart';
import 'asistencia_view.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 1;
  final UserService _userService = UserService();
  String _displayName = "Cargando..."; 

  @override
  void initState() {
    super.initState();
    _loadUserDisplayName();
  }

  Future<void> _loadUserDisplayName() async {
    final data = await _userService.getCurrentUserProfile();
    if (data != null && mounted) {
      setState(() {
        String nombre = data['nombre'] ?? "Usuario";
        String apellido = data['apellidoPaterno'] ?? data['apellido_paterno'] ?? "";
        _displayName = "$nombre $apellido".trim();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      AsistenciaView(role: widget.role),
      ClasesView(role: widget.role),
      TareasView(role: widget.role),
      AgendaScreen(isTeacher: widget.role.toLowerCase() == 'maestro'),
    ];

    // =========================================================
    // MENÚ
    // =========================================================
    final List<BottomNavigationBarItem> menuItems = [
      const BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'Asistencia'),
      const BottomNavigationBarItem(icon: Icon(Icons.group_outlined), label: 'Clases'),
      const BottomNavigationBarItem(icon: Icon(Icons.article_outlined), label: 'Tareas'),
      const BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), label: 'Agenda'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF2A364E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A364E),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('ASISTEC', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: 1.5)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Row(
              children: [
                Text(_displayName, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(width: 5),
                IconButton(
                  onPressed: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => ProfileScreen(role: widget.role))
                  ),
                  icon: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.1), 
                    radius: 20, 
                    child: const Icon(Icons.person, color: Colors.white70)
                  ),
                ),
              ],
            ),
          ),
        ],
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
        child: screens[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF2A364E),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white38,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: menuItems,
      ),
    );
  }
}