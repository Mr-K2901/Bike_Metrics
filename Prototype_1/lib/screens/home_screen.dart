import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/fuel_provider.dart';
import '../models/fuel_log.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<FuelProvider>(context, listen: false).loadRecentLogs());
  }

  Future<void> _handleAction(BuildContext context, bool isReserve) async {
    final ImagePicker picker = ImagePicker();
    // In a real device this opens camera. In simulator it opens gallery usually.
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      if (!context.mounted) return;
      Navigator.pushNamed(
        context,
        '/pending',
        arguments: {
          'imagePath': photo.path,
          'isReserve': isReserve,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fuelProvider = Provider.of<FuelProvider>(context);
    final logs = fuelProvider.recentLogs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BIKE METRICS'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Dashboard
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black, // or slight grey
            child: Column(
              children: [
                const Text(
                  'AVG MILEAGE',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                Text(
                  '45.2 km/l', // Placeholder for now, wired to provider later
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(blurRadius: 10, color: Colors.greenAccent.withOpacity(0.5))
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const LinearProgressIndicator(
                  value: 0.7, // Dummy value
                  backgroundColor: Colors.grey,
                  color: Colors.orangeAccent,
                  minHeight: 10,
                ),
                const SizedBox(height: 5),
                const Text('Range Remaining (Est. 120km)', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 20),
                // Service Alert (Conditional)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Service Due in 200km', style: TextStyle(color: Colors.orange)),
                    ],
                  ),
                )
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                return ListTile(
                  leading: Icon(
                    log.isReserveEvent ? Icons.local_gas_station : Icons.water_drop,
                    color: log.isReserveEvent ? Colors.orangeAccent : Colors.greenAccent,
                  ),
                  title: Text('${log.odometer} km'),
                  subtitle: Text(log.date),
                  trailing: Text('₹${log.amountPaid}'),
                );
              },
            ),
          ),
          
          // Bottom Actions
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 80,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        side: const BorderSide(color: Colors.orangeAccent, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _handleAction(context, true),
                      child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 30),
                            Text("HIT RESERVE", style: TextStyle(color: Colors.orangeAccent)),
                          ]),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 80,
                    child: ElevatedButton(
                       style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        side: const BorderSide(color: Colors.greenAccent, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _handleAction(context, false), // Filled Fuel
                      child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_gas_station, color: Colors.greenAccent, size: 30),
                            Text("FILLED FUEL", style: TextStyle(color: Colors.greenAccent)),
                          ]),
                    ),
                  ),
                ),
              ],
            ),
          )
          
        ],
      ),
    );
  }
}
