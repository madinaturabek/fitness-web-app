import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        title: const Text('Көмек және қолдау'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'ЖҚС (Жиі қойылатын сұрақтар)',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          _buildFaqItem('Қалай брондауға болады?', 'Басты беттегі жаттығулар тізімінен қалаған жаттығуды таңдап, "Брондау" батырмасын басыңыз.'),
          _buildFaqItem('Броньды қалай жоюға болады?', '"Менің брондарым" бөліміне өтіп, әр броньның жанындағы қоқыс жәшігі белгішесін басыңыз.'),
          _buildFaqItem('PRO жазылу дегеніміз не?', 'PRO жазылу сізге AI бапкерге, кеңейтілген статистикаға және басым брондауға қол жеткізуге мүмкіндік береді.'),
          const SizedBox(height: 40),
          Text(
            'Бізбен байланысу',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.email, color: Color(0xFFFF6B35)),
            title: const Text('Электрондық пошта', style: TextStyle(color: Colors.white)),
            subtitle: const Text('support@fitnesspro.kz', style: TextStyle(color: Colors.grey)),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.phone, color: Color(0xFFFF6B35)),
            title: const Text('Байланыс телефоны', style: TextStyle(color: Colors.white)),
            subtitle: const Text('+7 777 123 4567', style: TextStyle(color: Colors.grey)),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.chat, color: Color(0xFFFF6B35)),
            title: const Text('Telegram чат-бот', style: TextStyle(color: Colors.white)),
            subtitle: const Text('@FitnessProSupportBot', style: TextStyle(color: Colors.grey)),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      collapsedIconColor: Colors.white,
      iconColor: const Color(0xFFFF6B35),
      title: Text(question, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white70, height: 1.5),
            child: Text(answer),
          ),
        ),
      ],
    );
  }
}
