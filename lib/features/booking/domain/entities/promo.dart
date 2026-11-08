import 'package:equatable/equatable.dart';

/// A discount applied to a fare.
sealed class Promo extends Equatable {
  const Promo();
}

/// Takes [amount] paisa off, never more than the fare.
final class FlatPromo extends Promo {
  const FlatPromo(this.amount);

  final int amount;

  @override
  List<Object?> get props => [amount];
}

/// Takes [percent] (1 to 100) off, rounded to whole rupees.
final class PercentPromo extends Promo {
  const PercentPromo(this.percent);

  final int percent;

  @override
  List<Object?> get props => [percent];
}
