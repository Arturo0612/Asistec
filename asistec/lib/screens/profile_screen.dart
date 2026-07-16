import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/user_service.dart'; 
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String role;
  const ProfileScreen({super.key, required this.role});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final data = await _userService.getCurrentUserProfile();
    if (mounted) {
      setState(() {
        userData = data;
        isLoading = false;
      });
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()), 
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    String nombre = userData?['nombre'] ?? 'Cargando...';
    String apeP = userData?['apellidoPaterno'] ?? '';
    String apeM = userData?['apellidoMaterno'] ?? '';
    String nombreCompleto = '$nombre $apeP $apeM'.trim();

    String matricula = userData?['matricula'] ?? 'N/A';
    String infoExtra = userData?['carrera'] ?? 'Personal Docente';
    String email = userData?['email'] ?? 'Sin correo';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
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
        child: SafeArea(
          child: isLoading 
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, size: 80, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      nombreCompleto, 
                      textAlign: TextAlign.center, 
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)
                    ),
                    Text('Matrícula: $matricula', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 40),
                    _item(Icons.school, infoExtra),
                    _item(Icons.email, email),
                    _item(Icons.verified_user, 'Rol: ${widget.role}'),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => _cerrarSesion(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withOpacity(0.8),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  Widget _item(IconData i, String t) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(i, color: Colors.white70),
          const SizedBox(width: 15),
          Expanded(child: Text(t, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}