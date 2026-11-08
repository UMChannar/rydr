import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

enum RideOptionsStatus { initial, loading, success, empty, failure }

/// Why there is nothing to show when the status is [RideOptionsStatus.empty].
enum RideOptionsEmptyReason { noRoute, tooClose }

/// The priced ride types of the trip being planned, and the one picked.
final class RideOptionsState extends Equatable {
  const RideOptionsState({
    this.status = RideOptionsStatus.initial,
    this.quote,
    this.selectedType = RideType.economy,
    this.failure,
    this.emptyReason,
  });

  final RideOptionsStatus status;
  final RideQuote? quote;
  final RideType selectedType;
  final Failure? failure;
  final RideOptionsEmptyReason? emptyReason;

  /// A new quote is loading while the previous one is still on screen.
  bool get isRefreshing => status == RideOptionsStatus.loading && quote != null;

  RideOption? get selectedOption => quote?.optionFor(selectedType);

  /// When the rider would arrive with the selected ride type, if known.
  DateTime? get selectedArrival {
    final option = selectedOption;
    return option == null ? null : quote?.arrivalFor(option);
  }

  /// Omitting [failure] or [emptyReason] clears it. [clearQuote] drops the quote.
  RideOptionsState copyWith({
    RideOptionsStatus? status,
    RideQuote? quote,
    bool clearQuote = false,
    RideType? selectedType,
    Failure? failure,
    RideOptionsEmptyReason? emptyReason,
  }) => RideOptionsState(
    status: status ?? this.status,
    quote: clearQuote ? null : (quote ?? this.quote),
    selectedType: selectedType ?? this.selectedType,
    failure: failure,
    emptyReason: emptyReason,
  );

  @override
  List<Object?> get props => [
    status,
    quote,
    selectedType,
    failure,
    emptyReason,
  ];
}
