import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        title: const Text('Құпиялылық саясаты'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Құпиялылық және\nДеректерді қорғау саясаты',
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Соңғы жаңартылған күні: 01 Қаңтар 2026 ж.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 30),
              
              _buildSection(
                '1. Жалпы ережелер',
                'Осы Құпиялылық саясаты (әрі қарай – Саясат) FitnessPro мобильді қосымшасын (әрі қарай – Қосымша) пайдаланушылардың жеке деректерін жинау, өңдеу, сақтау және қорғау тәртібін белгілейді.\n\nҚосымшаны пайдалану арқылы сіз осы Саясаттың шарттарымен және жеке деректеріңізді өңдеумен келісесіз.',
              ),
              
              _buildSection(
                '2. Жиналатын деректер',
                'Біз келесі жеке деректерді жинаймыз және өңдейміз:\n\n'
                '• Аты-жөні\n'
                '• Электрондық пошта мекенжайы (e-mail)\n'
                '• Телефон нөмірі\n'
                '• Жаттығулар мен брондаулар тарихы\n'
                '• Төлемдер тарихы (карта мәліметтері толық сақталмайды, тек төлемді растау үшін қолданылады)\n',
              ),
              
              _buildSection(
                '3. Деректерді пайдалану мақсаттары',
                'Сіздің жеке деректеріңіз келесі мақсаттар үшін пайдаланылады:\n\n'
                '• Қосымшада аккаунт жасау және қызмет көрсету\n'
                '• Жаттығу залдарына брондауды рәсімдеу\n'
                '• Маңызды хабарламаларды (соның ішінде броньды растау немесе жою) жіберу\n'
                '• Парольді қалпына келтіру және қауіпсіздікті қамтамасыз ету\n'
                '• Қосымшаның жұмысын жақсарту және статистикалық талдау жасау',
              ),
              
              _buildSection(
                '4. Деректерді қорғау',
                'Біз сіздің жеке деректеріңіздің қауіпсіздігін қамтамасыз ету үшін қажетті ұйымдастырушылық және техникалық шараларды қолданамыз. Деректер шифрланған түрде сақталады және үшінші тұлғаларға (заңда көзделген жағдайларды қоспағанда) берілмейді.',
              ),
              
              _buildSection(
                '5. Пайдаланушының құқықтары',
                'Сіз өзіңіздің жеке деректеріңізді өзгертуге, жаңартуға немесе жоюға құқылысыз (Қосымшаның "Баптаулар" немесе "Профиль" бөлімі арқылы).',
              ),
              
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.5)),
                ),
                child: const Text(
                  'Егер сізде Құпиялылық саясаты бойынша сұрақтар туындаса, "Көмек және қолдау" бөлімі арқылы қолдау қызметіне хабарласуыңызға болады.',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6B35),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
