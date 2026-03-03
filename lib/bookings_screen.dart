import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_provider.dart';
import 'api_service.dart';

class BookingsScreen extends StatefulWidget {
  @override
  _BookingsScreenState createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<dynamic> _myBookings = [];
  bool _isLoading = true;
  bool _isCalendarView = false;
  
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _fetchMyBookings();
  }

  Future<void> _fetchMyBookings() async {
    setState(() => _isLoading = true);
    final email = Provider.of<AuthProvider>(context, listen: false).userEmail;
    
    try {
      final headers = await ApiService.getHeaders();
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/bookings'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final allBookings = data['data'] as List<dynamic>;
        
        setState(() {
          _myBookings = allBookings.where((b) => b['email'] == email).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Booking fetch error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cancelBooking(String id) async {
    setState(() => _isLoading = true);
    final response = await ApiService.cancelBooking(id);
    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Бронь сәтті жойылды! / Бронь отменена!')),
      );
      _fetchMyBookings();
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Қате / Ошибка')),
      );
    }
  }

  List<dynamic> _getBookingsForDay(DateTime day) {
    return _myBookings.where((b) {
      if (b['date'] == null) return false;
      try {
        final bDate = DateTime.parse(b['date']);
        return isSameDay(bDate, day);
      } catch (_) {
        return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Менің брондарым'),
        backgroundColor: const Color(0xFF0A0E27),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isCalendarView ? Icons.list : Icons.calendar_month),
            onPressed: () {
              setState(() {
                _isCalendarView = !_isCalendarView;
              });
            },
          )
        ],
      ),
      backgroundColor: const Color(0xFF0A0E27),
      body: _isLoading
          ? _buildShimmer()
          : _isCalendarView
              ? _buildCalendarView()
              : _buildListView(_myBookings),
    );
  }

  Widget _buildCalendarView() {
    final bookingsForSelectedDay = _getBookingsForDay(_selectedDay ?? _focusedDay);

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 90)),
          lastDay: DateTime.now().add(const Duration(days: 365)),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          eventLoader: (day) => _getBookingsForDay(day),
          calendarStyle: CalendarStyle(
            defaultTextStyle: const TextStyle(color: Colors.white),
            weekendTextStyle: const TextStyle(color: Colors.white70),
            outsideTextStyle: const TextStyle(color: Colors.grey),
            selectedDecoration: const BoxDecoration(
              color: Color(0xFFFF6B35),
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: const Color(0xFF1AB7EA).withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            markerDecoration: const BoxDecoration(
              color: Color(0xFF1AB7EA),
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: const HeaderStyle(
            titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
            formatButtonVisible: false,
            leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
            rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
          ),
          daysOfWeekStyle: const DaysOfWeekStyle(
            weekdayStyle: TextStyle(color: Colors.white70),
            weekendStyle: TextStyle(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: bookingsForSelectedDay.isEmpty
              ? _buildEmptyState('Бұл күні бронь жоқ')
              : _buildListView(bookingsForSelectedDay),
        ),
      ],
    );
  }

  Widget _buildListView(List<dynamic> bookingsList) {
    if (bookingsList.isEmpty) return _buildEmptyState('Сізде әлі бронь жоқ.');
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookingsList.length,
      itemBuilder: (context, index) {
        final b = bookingsList[index];
        return Card(
          color: const Color(0xFF1AB7EA).withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: const Color(0xFF1AB7EA).withOpacity(0.3)),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF1AB7EA),
              child: Icon(Icons.fitness_center, color: Colors.white),
            ),
            title: Text(b['workoutType'] ?? b['service'] ?? 'Workout', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text('${b['gym'] ?? ''}\nКүні: ${b['date']} | Уақыт: ${b['time'] ?? ''}', style: const TextStyle(color: Colors.white70)),
            trailing: IconButton(
              icon: const Icon(Icons.cancel, color: Colors.redAccent),
              tooltip: 'Броньды жою',
              onPressed: () {
                _showCancelDialog(b['id'].toString());
              },
            ),
          ),
        );
      },
    );
  }

  void _showCancelDialog(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2235),
        title: const Text('Броньды жою', style: TextStyle(color: Colors.white)),
        content: const Text('Бұл броньды шынымен болдырмағыңыз келе ме?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Артқа', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _cancelBooking(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Жою', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[800]),
          const SizedBox(height: 16),
          Text(text, style: const TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[800]!,
        highlightColor: Colors.grey[700]!,
        child: Container(
          height: 80,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
