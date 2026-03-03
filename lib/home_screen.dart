import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'api_service.dart';
import 'auth_provider.dart';
import 'fake_payment_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCity = 'astana';
  List<dynamic> _workouts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    setState(() => _isLoading = true);
    final workouts = await ApiService.getWorkouts(_selectedCity);
    setState(() {
      _workouts = workouts;
      _isLoading = false;
    });
  }

  void _showBookingDialog(dynamic workout) {
    showDialog(
      context: context,
      builder: (context) => _BookingDialog(workout: workout),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = Provider.of<AuthProvider>(context).userName;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF0A0E27),
            title: Text(
              'Сәлем, $userName 💪',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  setState(() => _selectedCity = value);
                  _loadWorkouts();
                },
                itemBuilder: (BuildContext context) {
                  return [
                    const PopupMenuItem(value: 'astana', child: Text('🏙️ Астана')),
                    const PopupMenuItem(value: 'almaty', child: Text('🏔️ Алматы')),
                    const PopupMenuItem(value: 'shymkent', child: Text('🌟 Шымкент')),
                  ];
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Chip(
                    backgroundColor: const Color(0xFFFF6B35).withOpacity(0.2),
                    label: Text(
                      _selectedCity.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 200,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF004E89).withOpacity(0.8),
                    const Color(0xFFFF6B35).withOpacity(0.8),
                  ],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Калория жағуға дайынсыз ба?',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text('Келесі жаттығуды қазір брондаңыз', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: const Text('Қолжетімді жаттығулар', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          if (_isLoading)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Shimmer.fromColors(
                  baseColor: Colors.grey[800]!,
                  highlightColor: Colors.grey[700]!,
                  child: Container(
                    height: 120,
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                childCount: 3,
              ),
            )
          else if (_workouts.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('Бұл қала үшін жаттығулар табылмады.')),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final workout = _workouts[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: const Color(0xFFFF6B35).withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: const Color(0xFFFF6B35).withOpacity(0.2)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Text(workout['emoji'] ?? '💪', style: const TextStyle(fontSize: 40)),
                      title: Text(workout['name'] ?? 'Workout', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${workout['duration'] ?? '60 мин'} | ₸${workout['price'] ?? 0}\nБапкер: ${workout['trainer'] ?? 'Кезекші'}'),
                      trailing: ElevatedButton(
                        onPressed: () => _showBookingDialog(workout),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B35),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Брондау'),
                      ),
                    ),
                  );
                },
                childCount: _workouts.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingDialog extends StatefulWidget {
  final dynamic workout;
  const _BookingDialog({required this.workout});

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  bool _isSubmitting = false;
  
  List<dynamic> _gyms = [];
  String? _selectedGym;
  bool _isLoadingGyms = true;

  @override
  void initState() {
    super.initState();
    _loadGyms();
  }

  Future<void> _loadGyms() async {
    final city = widget.workout['city'] ?? 'astana';
    final gyms = await ApiService.getGyms(city);
    setState(() {
      _gyms = gyms;
      if (_gyms.isNotEmpty) {
        _selectedGym = _gyms[0]['name'];
      } else {
        _selectedGym = 'Default Gym'; 
      }
      _isLoadingGyms = false;
    });
  }

  Future<void> _submitBooking() async {
    setState(() => _isSubmitting = true);
    final userEmail = Provider.of<AuthProvider>(context, listen: false).userEmail;
    final userName = Provider.of<AuthProvider>(context, listen: false).userName;
    
    final nameParts = userName.split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts[0] : 'User';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'FitnessPro';

    final timeString = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    final paymentSuccess = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FakePaymentScreen(amount: widget.workout['price'].toString()),
      ),
    );

    if (paymentSuccess != true) {
      setState(() => _isSubmitting = false);
      return; 
    }

    final response = await ApiService.bookWorkout({
      'firstName': firstName,
      'lastName': lastName,
      'email': userEmail,
      'phone': '+70000000000',
      'service': widget.workout['name'],
      'gym': _selectedGym ?? 'Unknown Gym',
      'workoutType': widget.workout['name'],
      'date': _selectedDate.toIso8601String().split('T')[0],
      'time': timeString,
      'price': widget.workout['price'],
      'city': widget.workout['city'] ?? 'astana',
      'language': 'ru',
    });

    setState(() => _isSubmitting = false);

    if (!mounted) return;
    Navigator.pop(context); // Close dialog

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🎉 Брондау сәтті өтті! "Брондар" бөлімін тексеріңіз.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Брондау қатесі')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0A0E27),
      title: Text('${widget.workout['name']} брондау'),
      content: _isLoadingGyms 
        ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
        : SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Бағасы: ₸${widget.workout['price']}'),
                const SizedBox(height: 15),
                const Text('Залды таңдаңыз:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                if (_gyms.isNotEmpty)
                  DropdownButton<String>(
                    value: _selectedGym,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E2235),
                    items: _gyms.map<DropdownMenuItem<String>>((g) {
                      return DropdownMenuItem<String>(
                        value: g['name'],
                        child: Text(g['name'], overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedGym = val),
                  )
                else
                  Text(_selectedGym ?? 'Залдар табылмады'),
                const SizedBox(height: 20),
                const Text('Күні мен Уақыты:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 14),
                        label: Text(_selectedDate.toLocal().toString().split(' ')[0], style: const TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (picked != null) setState(() => _selectedDate = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.access_time, size: 14),
                        label: Text(_selectedTime.format(context), style: const TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime,
                          );
                          if (picked != null) setState(() => _selectedTime = picked);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болдырмау')),
        ElevatedButton(
          onPressed: (_isSubmitting || _isLoadingGyms) ? null : _submitBooking,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35)),
          child: _isSubmitting 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
            : const Text('Растау'),
        ),
      ],
    );
  }
}
