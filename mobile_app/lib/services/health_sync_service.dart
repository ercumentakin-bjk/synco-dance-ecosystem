import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthSyncService {
  final Health health = Health();

  static final List<HealthDataType> types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.HEART_RATE,
  ];

  Future<bool> requestPermissions() async {
    // Request permission for each type
    bool? hasPermissions = await health.hasPermissions(types);
    if (hasPermissions != true) {
      bool authorized = await health.requestAuthorization(types);
      return authorized;
    }
    return true;
  }

  Future<List<HealthDataPoint>> fetchAndSyncData() async {
    bool authorized = await requestPermissions();
    if (!authorized) return [];

    DateTime now = DateTime.now();
    DateTime yesterday = now.subtract(const Duration(days: 1));

    List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
      startTime: yesterday,
      endTime: now,
      types: types,
    );
    
    // In a real app, you would POST this to the backend:
    // await dio.post('/users/sync-health', data: healthData.map((e) => e.toJson()).toList());
    
    return healthData;
  }
}
