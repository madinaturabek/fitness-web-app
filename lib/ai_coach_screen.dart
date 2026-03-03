import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiCoachScreen extends StatefulWidget {
  @override
  _AiCoachScreenState createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final TextEditingController _promptController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text': 'Сәлем! Мен сіздің AI Фитнес бапкеріңізбін. Мақсаттарыңызды айтыңыз (мысалы: "Салмақ тастағым келеді" немесе "Бұлшықет өсіргім келеді").',
    }
  ];
  bool _isTyping = false;

  void _sendMessage() async {
    final text = _promptController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _promptController.clear();
      _isTyping = true;
    });

    // Fake AI Delay
    await Future.delayed(const Duration(seconds: 3));

    String aiResponse = "";
    if (text.toLowerCase().contains("weight") || text.toLowerCase().contains("похуд")) {
      aiResponse = "🏋️‍♀️ Салмақ тастау жоспары:\n1️⃣ Күнделікті 30 мин кардио\n2️⃣ Аптасына 3 рет күш жаттығулары\n3️⃣ 300 ккал калория тапшылығы\n\nҚосымшада 'Кроссфит' жаттығуына жазылуды ұсынамын!";
    } else if (text.toLowerCase().contains("muscle") || text.toLowerCase().contains("мышц")) {
      aiResponse = "💪 Бұлшықет өсіру жоспары:\n1️⃣ Аптасына 4 рет ауыр салмақ көтеру\n2️⃣ Негізгі жаттығуларға назар аудару (Отырып тұру, Жерден көтеру)\n3️⃣ Ақуызға бай диета (дене салмағының кг үшін 1.6г)\n\nҚосымшада 'Силовые тренировки' жазылуды ұсынамын!";
    } else {
      aiResponse = "Бұл тамаша мақсат! Тұрақтылық өте маңызды. Дұрыс тамақтану мен белсенді жаттығуларды біріктіріңіз. Бастау үшін 'Басты' бөліміндегі жаттығуларды қарап шығыңыз! 🚀";
    }

    setState(() {
      _messages.add({'isUser': false, 'text': aiResponse});
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.smart_toy, color: Color(0xFF1AB7EA)),
            const SizedBox(width: 8),
            Text('AI Бапкер (Beta)', style: GoogleFonts.montserrat()),
          ],
        ),
        backgroundColor: const Color(0xFF0A0E27),
        elevation: 0,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('PRO', style: TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold))),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return _buildTypingIndicator();
                }
                final msg = _messages[index];
                return _buildMessageBubble(msg['text'], msg['isUser']);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0E27),
              border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    decoration: InputDecoration(
                      hintText: 'Фитнес мақсатыңызды енгізіңіз...',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: const Color(0xFF1AB7EA),
                  radius: 24,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isUser 
              ? [const Color(0xFF004E89), const Color(0xFF1AB7EA)]
              : [const Color(0xFF2A2D3E), const Color(0xFF1E2130)],
          ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 20),
          ),
          border: isUser ? null : Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2D3E),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1AB7EA))),
            SizedBox(width: 12),
            Text('AI талдауда...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
