class FuelLog {
  final int? id;
  final String date;
  final int odometer;
  final double fuelLiters;
  final double amountPaid;
  final double pricePerLiter;
  final bool isReserveEvent;
  final String? odoImagePath;
  final String? meterImagePath;

  FuelLog({
    this.id,
    required this.date,
    required this.odometer,
    required this.fuelLiters,
    required this.amountPaid,
    required this.pricePerLiter,
    required this.isReserveEvent,
    this.odoImagePath,
    this.meterImagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'odometer': odometer,
      'fuel_liters': fuelLiters,
      'amount_paid': amountPaid,
      'price_per_liter': pricePerLiter,
      'is_reserve_event': isReserveEvent ? 1 : 0,
      'odo_image_path': odoImagePath,
      'meter_image_path': meterImagePath,
    };
  }

  factory FuelLog.fromMap(Map<String, dynamic> map) {
    return FuelLog(
      id: map['id'],
      date: map['date'],
      odometer: map['odometer'],
      fuelLiters: map['fuel_liters'],
      amountPaid: map['amount_paid'],
      pricePerLiter: map['price_per_liter'],
      isReserveEvent: map['is_reserve_event'] == 1,
      odoImagePath: map['odo_image_path'],
      meterImagePath: map['meter_image_path'],
    );
  }
}
