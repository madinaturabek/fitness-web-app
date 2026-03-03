class Booking {
  int? id;
  String service;
  String date;
  String time;

  Booking({this.id, required this.service, required this.date, required this.time});

  Map<String, dynamic> toMap() {
    return {'id': id, 'service': service, 'date': date, 'time': time};
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      service: map['service'],
      date: map['date'],
      time: map['time'],
    );
  }
}
