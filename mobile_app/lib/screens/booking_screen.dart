import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../services/api_client.dart';
import '../models/booking.dart';

class BookingScreen extends StatefulWidget {
  final String storeSlug;

  const BookingScreen({Key? key, required this.storeSlug}) : super(key: key);

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  
  List<AppointmentType> _appointmentTypes = [];
  AppointmentType? _selectedType;
  
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  List<SlotResponse> _availableSlots = [];
  SlotResponse? _selectedSlot;
  
  bool _isLoadingTypes = true;
  bool _isLoadingSlots = false;

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    try {
      final response = await ApiClient.dio.get('/booking/${widget.storeSlug}/appointment-types');
      final types = (response.data as List).map((t) => AppointmentType.fromJson(t)).toList();
      setState(() {
        _appointmentTypes = types;
        if (types.isNotEmpty) _selectedType = types.first;
        _isLoadingTypes = false;
      });
      
      if (_selectedType != null) {
        // Select today and load slots
        _onDaySelected(DateTime.now(), DateTime.now());
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  Future<void> _loadSlots(DateTime date) async {
    if (_selectedType == null) return;
    
    setState(() {
      _isLoadingSlots = true;
      _availableSlots = [];
      _selectedSlot = null;
    });

    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    // Simplified timezone logic. In a real app, use Flutter timezone package
    final timezone = "UTC"; 

    try {
      final response = await ApiClient.dio.get(
        '/booking/${widget.storeSlug}/availability',
        queryParameters: {
          'date': dateStr,
          'duration_minutes': _selectedType!.durationMinutes,
          'timezone': timezone,
        }
      );
      
      final slots = (response.data as List).map((s) => SlotResponse.fromJson(s)).toList();
      setState(() {
        _availableSlots = slots;
        _isLoadingSlots = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingSlots = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saatler yüklenemedi: $e')));
      }
    }
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });
      _loadSlots(selectedDay);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingTypes) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_appointmentTypes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Randevu Al')),
        body: const Center(child: Text('Bu mağaza henüz randevu kabul etmiyor.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Randevu Al')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Görüşme Türü Seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _appointmentTypes.length,
                itemBuilder: (context, index) {
                  final type = _appointmentTypes[index];
                  final isSelected = _selectedType?.id == type.id;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedType = type;
                      });
                      if (_selectedDay != null) _loadSlots(_selectedDay!);
                    },
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.2) : Theme.of(context).colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(type.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2),
                          const Spacer(),
                          Text('${type.durationMinutes} dk', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('\$${type.price.toStringAsFixed(2)}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Tarih Seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            
            Card(
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 90)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: _onDaySelected,
                calendarFormat: CalendarFormat.month,
                availableCalendarFormats: const {CalendarFormat.month: 'Month'},
                headerStyle: const HeaderStyle(titleCentered: true),
                calendarStyle: CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Saat Seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            if (_isLoadingSlots)
              const Center(child: CircularProgressIndicator())
            else if (_availableSlots.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Center(
                  child: Text(
                    _selectedDay == null ? 'Lütfen bir gün seçin.' : 'Bu gün için uygun saat bulunmuyor.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableSlots.map((slot) {
                  final isSelected = _selectedSlot == slot;
                  final timeStr = DateFormat('HH:mm').format(slot.startAt);
                  
                  return ChoiceChip(
                    label: Text(timeStr),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedSlot = selected ? slot : null;
                      });
                    },
                  );
                }).toList(),
              ),
              
            const SizedBox(height: 100), // Bottom padding
          ],
        ),
      ),
      bottomSheet: _selectedSlot != null 
        ? Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, -5))],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  context.push('/booking/${widget.storeSlug}/confirm', extra: {
                    'type': _selectedType,
                    'slot': _selectedSlot,
                  });
                },
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Devam Et', style: TextStyle(fontSize: 18)),
              ),
            ),
          )
        : null,
    );
  }
}
