class AppointmentType {
  final String id;
  final String title;
  final String description;
  final int durationMinutes;
  final double price;
  final String color;

  AppointmentType({
    required this.id,
    required this.title,
    this.description = '',
    required this.durationMinutes,
    required this.price,
    this.color = '#4F46E5',
  });

  factory AppointmentType.fromJson(Map<String, dynamic> json) {
    return AppointmentType(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 60,
      price: json['price'] != null ? double.parse(json['price'].toString()) : 0.0,
      color: json['color'] ?? '#4F46E5',
    );
  }
}

class SlotResponse {
  final DateTime startAt;
  final DateTime endAt;

  SlotResponse({required this.startAt, required this.endAt});

  factory SlotResponse.fromJson(Map<String, dynamic> json) {
    return SlotResponse(
      startAt: DateTime.parse(json['start_at']).toLocal(),
      endAt: DateTime.parse(json['end_at']).toLocal(),
    );
  }
}

class Booking {
  final String id;
  final String clientEmail;
  final String clientName;
  final DateTime startAt;
  final DateTime endAt;
  final String status;
  final String? zoomLink;
  final AppointmentType? appointmentType;

  Booking({
    required this.id,
    required this.clientEmail,
    required this.clientName,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.zoomLink,
    this.appointmentType,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      clientEmail: json['client_email'],
      clientName: json['client_name'] ?? 'Misafir',
      startAt: DateTime.parse(json['start_at']).toLocal(),
      endAt: DateTime.parse(json['end_at']).toLocal(),
      status: json['status'] ?? 'pending',
      zoomLink: json['zoom_link'],
      appointmentType: json['appointment_type'] != null 
          ? AppointmentType.fromJson(json['appointment_type']) 
          : null,
    );
  }
}
