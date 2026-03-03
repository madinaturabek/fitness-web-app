import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static const String _bookingsKey = 'fitness_bookings';
  SharedPreferences? _prefs;

  Future<void> initDB() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<int> insertBooking(Booking b) async {
    final List<Booking> currentBookings = await getBookings();
    final newId = DateTime.now().millisecondsSinceEpoch;
    
    final newBooking = Booking(
      id: newId,
      service: b.service,
      date: b.date,
      time: b.time,
    );
    
    currentBookings.add(newBooking);
    await _saveBookings(currentBookings);
    return newId;
  }

  Future<List<Booking>> getBookings() async {
    if (_prefs == null) return [];
    
    final String? bookingsJson = _prefs!.getString(_bookingsKey);
    if (bookingsJson == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(bookingsJson);
      return decodedList.map((item) => Booking.fromMap(item as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error parsing bookings: $e');
      return [];
    }
  }

  Future<int> deleteBooking(int id) async {
    final List<Booking> currentBookings = await getBookings();
    final initialLength = currentBookings.length;
    
    currentBookings.removeWhere((b) => b.id == id);
    
    if (currentBookings.length < initialLength) {
      await _saveBookings(currentBookings);
      return 1; // 1 row deleted
    }
    return 0; // 0 rows deleted
  }

  Future<void> _saveBookings(List<Booking> bookings) async {
    if (_prefs == null) return;
    final String encodedBookings = jsonEncode(bookings.map((b) => b.toMap()).toList());
    await _prefs!.setString(_bookingsKey, encodedBookings);
  }
}

class BookingProvider extends ChangeNotifier {
  List<Booking> bookings = [];

  BookingProvider() {
    loadBookings();
  }

  Future<void> loadBookings() async {
    bookings = await DatabaseHelper.instance.getBookings();
    notifyListeners();
  }

  Future<void> addBooking(Booking b) async {
    await DatabaseHelper.instance.insertBooking(b);
    await loadBookings();
  }

  Future<void> deleteBooking(int id) async {
    await DatabaseHelper.instance.deleteBooking(id);
    await loadBookings();
  }
}
