import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = true;
  bool _emailAlertsEnabled = false;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Баптаулар'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'Қосымша баптаулары',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 20),
          _buildSwitchTile(
            'Хабарламалар',
            'Жаңа жаттығулар мен брондар туралы келетін push-хабарламалар',
            _notificationsEnabled,
            (val) => setState(() => _notificationsEnabled = val),
            context,
          ),
          _buildSwitchTile(
            'Қараңғы режим',
            'Қосымшаның интерфейсін қараңғы режимге ауыстыру',
            themeProvider.isDarkMode,
            (val) {
              themeProvider.toggleTheme();
            },
            context,
          ),
          _buildSwitchTile(
            'Email жіберу',
            'Науқандар мен жаңалықтарды электрондық поштаға алу',
            _emailAlertsEnabled,
            (val) => setState(() => _emailAlertsEnabled = val),
            context,
          ),
          const SizedBox(height: 30),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Қолданба тілі', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18)),
            subtitle: const Text('Қазақша', style: TextStyle(color: Colors.grey)),
            trailing: Icon(Icons.language, color: Theme.of(context).iconTheme.color),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Тілді ауыстыру әзірге қолжетімсіз')),
              );
            },
          ),
          const Divider(color: Colors.white24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Кэшті тазарту', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18)),
            trailing: Icon(Icons.delete_outline, color: Theme.of(context).iconTheme.color),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Кэш тазартылды!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged, BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      activeColor: const Color(0xFFFF6B35),
      value: value,
      onChanged: onChanged,
    );
  }
}
