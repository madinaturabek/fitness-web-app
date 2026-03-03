import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _register() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();

    // --- Валидация ---
    if (firstName.isEmpty || email.isEmpty || password.isEmpty) {
      _showError('Барлық міндетті өрістерді толтырыңыз');
      return;
    }

    // 1. Проверка имени (только буквы, без цифр и спецсимволов)
    final nameRegex = RegExp(r'^[a-zA-Zа-яА-ЯёЁ\s]+$');
    if (!nameRegex.hasMatch(firstName)) {
      _showError('Атыңызда тек әріптер болуы мүмкін');
      return;
    }
    if (lastName.isNotEmpty && !nameRegex.hasMatch(lastName)) {
      _showError('Тегіңізде тек әріптер болуы мүмкін');
      return;
    }

    // 2. Проверка Email
    final emailRegex = RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');
    if (!emailRegex.hasMatch(email)) {
      _showError('Жарамды электрондық поштаны енгізіңіз');
      return;
    }

    // 3. Проверка пароля (минимум 8 символов, 1 цифра, 1 спецсимвол)
    final passwordRegex = RegExp(r'^(?=.*[0-9])(?=.*[!@#$%^&*]).{8,}$');
    if (!passwordRegex.hasMatch(password)) {
      _showError('Құпиясөз 8 таңбадан, 1 саннан және 1 арнайы (!@#\$%^&*) белгіден тұруы керек');
      return;
    }
    // --- Конец Валидации ---

    setState(() => _isLoading = true);

    final response = await ApiService.register(
      firstName,
      lastName,
      email,
      password,
      phone,
    );

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тіркелу сәтті өтті! Жүйеге кіріңіз.'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else {
      _showError(response['message'] ?? 'Тіркелу қатесі');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF004E89), Color(0xFF0A0E27), Color(0xFF050813)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Аккаунт құру',
                  style: GoogleFonts.montserrat(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Бүгін FitnessPro-ға қосылып, жаттығуды бастаңыз',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[400]),
                ),
                const SizedBox(height: 30),
                _buildTextField('Аты', Icons.person, _firstNameController),
                const SizedBox(height: 16),
                _buildTextField('Тегі', Icons.person_outline, _lastNameController),
                const SizedBox(height: 16),
                _buildTextField('Эл. пошта', Icons.email, _emailController),
                const SizedBox(height: 16),
                _buildTextField('Телефон (міндетті емес)', Icons.phone, _phoneController),
                const SizedBox(height: 16),
                _buildTextField('Құпиясөз', Icons.lock, _passwordController, isPassword: true),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1AB7EA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Тіркелу',
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[500]),
        prefixIcon: Icon(icon, color: const Color(0xFF1AB7EA)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
