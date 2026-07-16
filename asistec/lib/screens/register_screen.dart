import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();

  final _nameController = TextEditingController();
  final _lastNamePController = TextEditingController();
  final _lastNameMController = TextEditingController();
  final _idController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedCareer;

  final List<String> _carreras = [
    'Ingeniería Aeronáutica',
    'Ingeniería Biomédica',
    'Ingeniería de Manufactura',
    'Ingeniería de Materiales',
    'Ingeniería en Administración y Sistemas',
    'Ingeniería en Automatización y Sistemas Inteligentes',
    'Ingeniería en Electromovilidad',
    'Ingeniería en Inteligencia Artificial',
    'Ingeniería en Tecnología de Software',
    'Ingeniería en Telecomunicaciones y Sistemas Electrónicos',
    'Ingeniería Mecánica y Administración',
    'Ingeniería Mecánica y Administración Empresarial',
    'Ingeniería Mecánica y Eléctrica',
    'Ingeniería Mecatrónica',
  ];

  bool _isLoading = false;
  // =========================================================
  // VALIDACIONES
  // =========================================================
  bool _isPasswordSecure(String pass) {
    return pass.length >= 8 && 
           RegExp(r'[a-zA-Z]').hasMatch(pass) && 
           RegExp(r'[0-9]').hasMatch(pass);
  }

  bool _isUANLEmail(String email) {
    return email.toLowerCase().endsWith('@uanl.edu.mx');
  }

  bool _isValidMatricula(String id) {
    return RegExp(r'^[0-9]{1,10}$').hasMatch(id);
  }

  void _handleRegister() async {
    if (_nameController.text.isEmpty || _idController.text.isEmpty || _selectedCareer == null) {
      _showSnackBar('Por favor, llena todos los campos');
      return;
    }
    if (!_isValidMatricula(_idController.text.trim())) {
      _showSnackBar('La matrícula debe contener solo números y máximo 10 dígitos');
      return;
    }

    if (!_isUANLEmail(_emailController.text.trim())) {
      _showSnackBar('Usa tu correo institucional @uanl.edu.mx');
      return;
    }

    if (!_isPasswordSecure(_passwordController.text)) {
      _showSnackBar('Contraseña: mín. 8 caracteres, letras y números');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Las contraseñas no coinciden');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.registerEstudiante(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        nombre: _nameController.text.trim(),
        apellidoP: _lastNamePController.text.trim(),
        apellidoM: _lastNameMController.text.trim(),
        matricula: _idController.text.trim(),
        carrera: _selectedCareer!,
      );
      
      if (mounted) {
        _showSnackBar('Registro exitoso');
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, 
            colors: [Color(0xFF647EB1), Color(0xFF4C5C9E)]
          )
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nueva Cuenta', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 25),
                _buildField('Nombre(s)', Icons.person_outline, _nameController),
                const SizedBox(height: 12),
                _buildField('Apellido Paterno', Icons.person_outline, _lastNamePController),
                const SizedBox(height: 12),
                _buildField('Apellido Materno', Icons.person_outline, _lastNameMController),
                const SizedBox(height: 12),
                _buildField(
                  'Matrícula / ID',
                  Icons.badge_outlined,
                  _idController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),
                const SizedBox(height: 12),
                
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: _selectedCareer,
                      dropdownColor: const Color(0xFF4C5C9E),
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        icon: Icon(Icons.school_outlined, color: Colors.white70, size: 20),
                        labelText: 'Carrera',
                        labelStyle: TextStyle(color: Colors.white60, fontSize: 12),
                        border: InputBorder.none,
                      ),
                      items: _carreras.map((String carrera) {
                        return DropdownMenuItem<String>(
                          value: carrera,
                          child: Text(carrera, softWrap: true, overflow: TextOverflow.visible),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedCareer = value),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                _buildField('Correo Institucional', Icons.email_outlined, _emailController),
                const SizedBox(height: 12),
                _buildField('Contraseña', Icons.lock_outline, _passwordController, isPassword: true),
                const SizedBox(height: 12),
                _buildField('Confirmar Contraseña', Icons.lock_reset, _confirmPasswordController, isPassword: true),
                const SizedBox(height: 35),
                
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6), 
                    minimumSize: const Size(double.infinity, 55), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text('Registrarme', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          border: InputBorder.none, 
          labelText: label, 
          labelStyle: const TextStyle(color: Colors.white60, fontSize: 12), 
          icon: Icon(icon, color: Colors.white70, size: 20),
        ),
      ),
    );
  }
}