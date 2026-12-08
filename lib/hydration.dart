import 'dart:math' as math;

enum Ion {
  sodium('Na+', 22.9898),
  potassium('K+', 39.0983),
  chloride('Cl−', 35.45);

  const Ion(this.symbol, this.mgPerMmol);
  final String symbol;
  final double mgPerMmol;
}

class Profile {
  const Profile(this.name, this.sweatRateLph, this.sweatNa, this.sweatK,
      this.baseNa, this.baseK);

  static const demos = [
    Profile('철수', .90, 42, 4.3, 12, 2.2),
    Profile('유리', .66, 33, 3.8, 10, 2.0),
    Profile('맹구', 1.14, 49, 4.9, 14, 2.5),
  ];

  final String name;
  final double sweatRateLph;
  final double sweatNa;
  final double sweatK;
  final double baseNa;
  final double baseK;

  double sweatConcentration(Ion ion) => switch (ion) {
    Ion.sodium => sweatNa,
    Ion.potassium => sweatK,
    Ion.chloride => sweatNa + sweatK,
  };

  double baseConcentration(Ion ion) => switch (ion) {
    Ion.sodium => baseNa,
    Ion.potassium => baseK,
    Ion.chloride => baseNa + baseK,
  };
}

class SupplyBatch {
  const SupplyBatch(this.profile, this.minutes);
  final Profile profile;
  final int minutes;

  static const stockMmolPerL = 1000.0;

  double get volumeL => profile.sweatRateLph * minutes / 60;
  double mmol(Ion ion) => profile.sweatConcentration(ion) * volumeL;
  double mg(Ion ion) => mmol(ion) * ion.mgPerMmol;

  // A 1 mol/L monovalent salt stock contains 1 mmol per mL.
  double get sodiumStockMl => mmol(Ion.sodium) / stockMmolPerL * 1000;
  double get potassiumStockMl => mmol(Ion.potassium) / stockMmolPerL * 1000;
  double get waterMl => volumeL * 1000 - sodiumStockMl - potassiumStockMl;
  bool get isEmpty => minutes == 0;
}

class HydrationSession {
  HydrationSession(this.profile);
  static const interval = 10;
  static const baseVolumeL = 0.0;
  static const capacityL = 1.0;

  final Profile profile;
  bool measured = false;
  bool running = false;
  bool hasStartedRunning = false;
  bool supplyEnabled = false;
  int elapsed = 0;
  int suppliedMinutes = 0;
  int bottleMinutes = 0;
  int batches = 0;

  SupplyBatch get remaining => SupplyBatch(profile, elapsed - suppliedMinutes);
  SupplyBatch get nextBatch => SupplyBatch(
    profile, remaining.minutes >= interval ? interval : 0,
  );
  double get bottleVolumeL => baseVolumeL + SupplyBatch(profile, bottleMinutes).volumeL;
  double bottleConcentration(Ion ion) {
    final volume = bottleVolumeL;
    if (volume == 0) return 0;
    final batch = SupplyBatch(profile, bottleMinutes);
    return (profile.baseConcentration(ion) * baseVolumeL + batch.mmol(ion)) / volume;
  }
  int get minutesUntilBatch => math.max(0, interval - remaining.minutes);
  bool get hasRoom => bottleVolumeL + SupplyBatch(profile, interval).volumeL <= capacityL + 1e-9;

  SupplyBatch? dispense() {
    final batch = nextBatch;
    if (!supplyEnabled || batch.isEmpty || !hasRoom) return null;
    suppliedMinutes += batch.minutes;
    bottleMinutes += batch.minutes;
    batches++;
    return batch;
  }

  void refreshBottle() => bottleMinutes = 0;
}
