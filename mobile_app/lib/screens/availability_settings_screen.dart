import 'package:flutter/material.dart';
import '../services/api_client.dart';

class AvailabilitySettingsScreen extends StatefulWidget {
  const AvailabilitySettingsScreen({Key? key}) : super(key: key);

  @override
  _AvailabilitySettingsScreenState createState() => _AvailabilitySettingsScreenState();
}

class _AvailabilitySettingsScreenState extends State<AvailabilitySettingsScreen> {
  
  // Maps 0-6 (Mon-Sun) to availability objects
  final List<Map<String, dynamic>> _weeklySchedule = List.generate(7, (index) => {
    'day_of_week': index,
    'is_active': index < 5, // Default Mon-Fri active
    'start_time': '09:00',
    'end_time': '17:00',
    'timezone': 'Europe/Istanbul',
  });
  
  bool _isSaving = false;

  final List<String> _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    // In real app, fetch existing configuration via GET `/dashboard/availability`
    // and populate `_weeklySchedule`
  }

  Future<void> _selectTime(BuildContext context, int dayIndex, bool isStart) async {
    final currentStr = isStart 
        ? _weeklySchedule[dayIndex]['start_time'] 
        : _weeklySchedule[dayIndex]['end_time'];
        
    final initialTime = TimeOfDay(
      hour: int.parse(currentStr.split(':')[0]), 
      minute: int.parse(currentStr.split(':')[1])
    );
    
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    
    if (pickedTime != null) {
      if (mounted) {
        setState(() {
          final timeStr = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
          if (isStart) {
            _weeklySchedule[dayIndex]['start_time'] = timeStr;
          } else {
            _weeklySchedule[dayIndex]['end_time'] = timeStr;
          }
        });
      }
    }
  }

  Future<void> _saveAvailability() async {
    setState(() => _isSaving = true);
    
    final activeDays = _weeklySchedule
        .where((day) => day['is_active'] == true)
        .map((day) => {
          'day_of_week': day['day_of_week'],
          'start_time': day['start_time'],
          'end_time': day['end_time'],
          'timezone': day['timezone'],
        })
        .toList();

    try {
      await ApiClient.dio.put('/booking/availability', data: activeDays);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Müsaitlik ayarları kaydedildi.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Müsaitlik Ayarları'),
        actions: [
          IconButton(
            icon: _isSaving 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.check),
            onPressed: _isSaving ? null : _saveAvailability,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blueAccent),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Çevrimiçi danışmanlık veya toplantılar için uygun olduğunuz standart saatleri belirleyin.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 7,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final dayData = _weeklySchedule[index];
                final bool isActive = dayData['is_active'];
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_days[index], style: TextStyle(fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                          value: isActive,
                          onChanged: (val) {
                            setState(() => dayData['is_active'] = val);
                          },
                        ),
                      ),
                      if (isActive) ...[
                        const Spacer(),
                        InkWell(
                          onTap: () => _selectTime(context, index, true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                            child: Text(dayData['start_time']),
                          ),
                        ),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: Text('-')),
                        InkWell(
                          onTap: () => _selectTime(context, index, false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                            child: Text(dayData['end_time']),
                          ),
                        ),
                      ] else 
                        const Expanded(child: Align(alignment: Alignment.centerRight, child: Text('Kapalı', style: TextStyle(color: Colors.grey)))),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveAvailability,
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
