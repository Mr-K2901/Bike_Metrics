import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/fuel_provider.dart';
import '../models/fuel_log.dart';

class PendingEntryScreen extends StatefulWidget {
  const PendingEntryScreen({super.key});

  @override
  State<PendingEntryScreen> createState() => _PendingEntryScreenState();
}

class _PendingEntryScreenState extends State<PendingEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _odoController = TextEditingController();
  final _amountController = TextEditingController();
  final _priceController = TextEditingController(text: '100.0'); // Default price
  
  String? _imagePath;
  bool _isReserve = false;
  double _calculatedLiters = 0.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _imagePath = args['imagePath'];
    _isReserve = args['isReserve'];
  }

  void _calculateLiters() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 1;
    setState(() {
      _calculatedLiters = amount / price;
    });
  }

  void _saveLog() {
    if (_formKey.currentState!.validate()) {
      final log = FuelLog(
        date: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        odometer: int.parse(_odoController.text),
        fuelLiters: _calculatedLiters,
        amountPaid: double.parse(_amountController.text),
        pricePerLiter: double.parse(_priceController.text),
        isReserveEvent: _isReserve,
        odoImagePath: _imagePath,
      );

      Provider.of<FuelProvider>(context, listen: false).addLog(log);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Entry')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_imagePath != null)
              SizedBox(
                height: 300,
                width: double.infinity,
                child: Image.file(File(_imagePath!), fit: BoxFit.cover),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _odoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Odometer Reading'),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                     const SizedBox(height: 10),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Amount Paid (₹)'),
                      onChanged: (_) => _calculateLiters(),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                     const SizedBox(height: 10),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price / Liter (₹)'),
                      onChanged: (_) => _calculateLiters(),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Refueled: ${_calculatedLiters.toStringAsFixed(2)} Liters',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                     const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isReserve ? Colors.orangeAccent : Colors.greenAccent,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: _saveLog,
                        child: const Text('SAVE RECORD', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
