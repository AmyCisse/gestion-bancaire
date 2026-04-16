// lib/patterns/transfer_strategy.dart
// PATTERN STRATÉGIE : différentes stratégies de calcul des frais selon le type de compte

// Interface (abstract class) de la stratégie
abstract class TransferFeeStrategy {
  double calculateFee(double amount);
  String get strategyName;
}

// ─── Stratégie 1 : Compte Standard (frais = 2%) ───────────────
class StandardFeeStrategy implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) => amount * 0.02;

  @override
  String get strategyName => 'Standard (2%)';
}

// ─── Stratégie 2 : Compte Premium (frais = 1%) ────────────────
class PremiumFeeStrategy implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) => amount * 0.01;

  @override
  String get strategyName => 'Premium (1%)';
}

// ─── Stratégie 3 : Compte VIP (frais fixes = 0.5 FCFA) ────────
class VipFeeStrategy implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) => 0.5;

  @override
  String get strategyName => 'VIP (frais fixes 0.5)';
}

// ─── Contexte : sélectionne la bonne stratégie ────────────────
class TransferContext {
  late TransferFeeStrategy _strategy;

  TransferContext(String accountType) {
    switch (accountType) {
      case 'premium':
        _strategy = PremiumFeeStrategy();
        break;
      case 'vip':
        _strategy = VipFeeStrategy();
        break;
      default:
        _strategy = StandardFeeStrategy();
    }
  }

  double getFee(double amount) => _strategy.calculateFee(amount);
  String get strategyName => _strategy.strategyName;

  void setStrategy(TransferFeeStrategy strategy) {
    _strategy = strategy;
  }
}
