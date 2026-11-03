import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';

/// Provides the trip draft and the saved places to everything in the rider
/// area, so the home screen, search and map pick share one trip. Signing out
/// leaves the area, which closes these blocs.
class BookingScope extends StatelessWidget {
  const BookingScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<BookingBloc>()),
        BlocProvider(
          create: (_) =>
              sl<PlaceShortcutsBloc>()
                ..add(const PlaceShortcutsSubscriptionRequested()),
        ),
      ],
      child: BlocListener<BookingBloc, BookingState>(
        listenWhen: (previous, current) =>
            previous.failure != current.failure && current.failure != null,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.failure!.message))),
        child: child,
      ),
    );
  }
}
