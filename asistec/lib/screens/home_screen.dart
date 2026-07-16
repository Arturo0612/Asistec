import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

// =========================================================
// INTERFAZ DE SELECCIÓN DE ROL (INICIO)
// =========================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isStudent = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF647EB1), Color(0xFF4C5C9E)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    _buildRoleSelector(),
                    const SizedBox(height: 40),
                    Icon(isStudent ? Icons.school : Icons.person, size: 100, color: Colors.white),
                    const SizedBox(height: 20), 
                    Transform.translate(
                      offset: const Offset(0, 50), 
                      child: SizedBox(
                        height: 300,
                        child: Image.asset('assets/imagenes/logo2.png', fit: BoxFit.contain), 
                      ),
                    )
                  ],
                ),
                _buildLoginActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      width: 250, height: 45,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(25)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            alignment: isStudent ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: 120, height: 38, margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            ),
          ),
          Row(
            children: [
              Expanded(child: GestureDetector(onTap: () => setState(() => isStudent = true), child: Center(child: Text('Estudiante', style: TextStyle(color: isStudent ? Colors.black : Colors.white, fontWeight: FontWeight.bold))))),
              Expanded(child: GestureDetector(onTap: () => setState(() => isStudent = false), child: Center(child: Text('Maestro', style: TextStyle(color: !isStudent ? Colors.black : Colors.white, fontWeight: FontWeight.bold))))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginActionButtons(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => Navigator.push( context, MaterialPageRoute( builder: (context) => LoginScreen( seleccion: isStudent ? "Estudiante" : "Maestro", ), ), ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text('Iniciar Sesión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 15),
        if (isStudent)
          OutlinedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 55),
              side: const BorderSide(color: Colors.white24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('Crear cuenta', style: TextStyle(color: Colors.white)),
          ),
      ],
    );
  }
}