import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
// import '../services/api_client.dart'; // Mocking data for UI due to no specific backend endpoint for "All Creator Bookings" yet
// Would typically hit GET /dashboard/bookings 
import '../models/booking.dart'; 

class CreatorCalendarScreen extends StatefulWidget {
  const CreatorCalendarScreen({Key? key}) : super(key: key);

  @override
  _CreatorCalendarScreenState createState() => _CreatorCalendarScreenState();
}

class _CreatorCalendarScreenState extends State<CreatorCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  
  // Mock data structure: Map of dates to lists of bookings
  final Map<DateTime, List<Booking>> _events = {};
  
  bool _isLoading = false; // Mock

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEventsForMonth(_focusedDay);
  }
  
  void _loadEventsForMonth(DateTime month) {
    // In real app, call API for bookings between first/last day of month
    // Ex: _apiClient.dio.get('/dashboard/bookings?start=...&end=...')
    // Mocking some appointments
    setState(() {
      final todayStr = DateTime(_focusedDay.year, _focusedDay.month, _focusedDay.day);
      _events[todayStr] = [
        Booking(
          id: '1',
          clientEmail: 'john@example.com',
          clientName: 'John Doe',
          startAt: DateTime.now().add(const Duration(hours: 1)),
          endAt: DateTime.now().add(const Duration(hours: 2)),
          status: 'confirmed',
          zoomLink: 'https://zoom.us/j/123456',
          appointmentType: AppointmentType(
            id: 'a1', title: '1:1 Danışmanlık', durationMinutes: 60, price: 50.0, color: '#4F46E5'
          )
        ),
      ];
    });
  }

  List<Booking> _getEventsForDay(DateTime day) {
    // TableCalendar uses UTC normalization for keys typically, or just matching Y-M-D
    final normalizedKey = DateTime(day.year, day.month, day.day);
    return _events[normalizedKey] ?? [];
  }

  void _showBookingDetails(Booking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 16, height: 16,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: booking.status == 'canceled' ? Colors.red : const Color(0xFFBDBDBD)),
                ),
                const SizedBox(width: 8),
                Text(
                  booking.status.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            Text(booking.appointmentType?.title ?? 'Randevu', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              '${DateFormat('dd MMM yyyy').format(booking.startAt)} • ${DateFormat('HH:mm').format(booking.startAt)} - ${DateFormat('HH:mm').format(booking.endAt)}',
              style: TextStyle(fontSize: 16, color: Colors.grey[400]),
            ),
            const Divider(height: 32),
            const Text('Müşteri Bilgileri', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(booking.clientName),
              subtitle: Text(booking.clientEmail),
            ),
            if (booking.zoomLink != null) ...[
              const Divider(height: 32),
              const Text('Toplantı Linki', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SelectableText(booking.zoomLink!, style: const TextStyle(color: Colors.blueAccent)),
            ],
            const SizedBox(height: 32),
            if (booking.status != 'canceled')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    // API call to cancel booking
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Randevuyu İptal Et'),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay ?? _focusedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Takvim & Randevular'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/availability-settings'),
          )
        ],
      ),
      body: Column(
        children: [
          TableCalendar<Booking>(
            firstDay: DateTime.utc(2023, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: _calendarFormat,
            eventLoader: _getEventsForDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() => _calendarFormat = format);
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
              _loadEventsForMonth(focusedDay);
            },
            
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), shape: BoxShape.circle),
              markerDecoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
            ),
          ),
          
          const Divider(),
          
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : selectedEvents.isEmpty
                ? const Center(child: Text('Bu güne ait randevu bulunmuyor.'))
                : ListView.builder(
                    itemCount: selectedEvents.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemBuilder: (context, index) {
                      final booking = selectedEvents[index];
                      // Use Color(int.parse(color.substring(1, 7), radix: 16) + 0xFF000000) for real hex mapping
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(DateFormat('HH:mm').format(booking.startAt), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(DateFormat('HH:mm').format(booking.endAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          title: Text(booking.appointmentType?.title ?? 'Randevu', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${booking.clientName}\n${booking.status == 'confirmed' ? "Onaylı" : "Bekliyor"}'),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showBookingDetails(booking),
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
           // Add Quick Block / Time off
        },
        child: const Icon(Icons.block),
        tooltip: 'Zamanı Kapat',
      ),
    );
  }
}
