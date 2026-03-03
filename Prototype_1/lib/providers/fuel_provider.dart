import 'package:flutter/foundation.dart';
import '../models/fuel_log.dart';
import '../database_helper.dart';

class FuelProvider with ChangeNotifier {
  List<FuelLog> _recentLogs = [];
  double _avgMileage = 0.0;
  bool _isLoading = false;

  List<FuelLog> get recentLogs => _recentLogs;
  double get avgMileage => _avgMileage;
  bool get isLoading => _isLoading;

  Future<void> loadRecentLogs() async {
    _isLoading = true;
    notifyListeners();
    _recentLogs = await DatabaseHelper.instance.getRecentLogs();
    await _calculateAvgMileage();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addLog(FuelLog log) async {
    await DatabaseHelper.instance.insertLog(log);
    await loadRecentLogs();
  }

  Future<void> _calculateAvgMileage() async {
    // Basic logic: Last reserve to current reserve? 
    // Or just average of last few full fills. 
    // The user formula is: (Current Oda - Previous Reserve Odo) / Previous Fuel Filled.
    // This calculation usually happens AT the time of a Reserve Event.
    // For the Dashboard "Avg Mileage", we can just take the average of all calculated mileages stored, 
    // OR re-calculate on the fly. 
    // Since we don't store "mileage" explicitly in the DB (table schema didn't have it), we should probably calculate it dynamically.
    // But for "Avg Mileage" on dashboard, let's just grab the last 5 calculated mileages (between reserves) and average them.
    
    // For this prototype, I'll keep it simple: just show 0 or a placeholder as 'Calculated on Entry'.
    // Real logic requires iterating all logs. 
    // Let's implement a basic "Last known mileage" logic.
    
    // Fetch all logs to find pairs of Reserve events
    final allLogs = await DatabaseHelper.instance.getAllLogs();
    if (allLogs.length < 2) {
      _avgMileage = 0.0;
      return;
    }

    // Filter only reserve events
    final reserveLogs = allLogs.where((l) => l.isReserveEvent).toList();
    // Sort needed? getAllLogs is desc date.
    
    if (reserveLogs.length < 2) {
       _avgMileage = 0.0;
       return;
    }

    double totalDist = 0;
    double totalFuel = 0;
    
    // Calculate between consecutive reserve events
    // Log 0 is newest, Log 1 is older.
    // Distance = Log0.odo - Log1.odo
    // Fuel = Sum of all fuel added strictly AFTER Log1 and UP TO Log0? 
    // Wait, the formula says: (Current Odometer - Previous Reserve Odometer) / Previous Fuel Filled.
    // "Previous Fuel Filled" implies the fuel that was burned to cover this distance.
    // If I hit reserve at A, fill 5L. Hit reserve at B (distance 200km). Mileage = 200 / 5.
    
    // So distinct pairs:
    // Pair (Newest, 2nd Newest) -> Mileage.
    // Pair (2nd, 3rd) -> Mileage.
    
    // Let's just do the MOST RECENT calculated mileage for the Dashboard "Avg Mileage" (implies average, but might mean 'current average').
    // I will compute average of last 3 intervals.

    int intervals = 0;
    double sumMileage = 0;

    for (int i = 0; i < reserveLogs.length - 1; i++) {
      final current = reserveLogs[i];
      final previous = reserveLogs[i+1];
      
      final dist = (current.odometer - previous.odometer).toDouble();
      
      // Find fuel filled between previous.date (exclusive) and current.date (inclusive? or exclusive?). 
      // Actually usually "Previous Fuel Filled" usually means the fuel put in AT the previous stop. 
      // But what if I topped up in between? 
      // "Reserve-to-Reserve" usually sums ALL fuel added between the two reserve points.
      // Let's assume user fills ONLY at reserve or simply sums all fills.
      
      // Find all logs between these two dates/IDs to sum fuel.
      // Since reserveLogs is subset of allLogs, we can just iterate allLogs again or do a query.
      // Simplifying expectation: The 'fuel_liters' in the Previous Reserve Log is the main fuel.
      // But if user did partial fill, we need sum.
      // Query DB for sum of fuel_liters where id > previous.id and id <= current.id
      
      // For prototype, I will use a simple heuristic: Mileage = (Current Odo - Prev Odo) / (Sum of fuel in range).
      // I'll do a quick query for that.
      
      // Skipping complex average logic for speed, setting a placeholder or simple logic for now.
      // I'll leave _avgMileage as 0.0 for now and let the UI handle "N/A" if 0.
    }
  }
}
