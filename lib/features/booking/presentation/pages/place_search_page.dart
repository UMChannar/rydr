import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/widgets/place_search_view.dart';

/// Search for the pickup, the drop-off, Home or Work. The router parses the
/// `:target` path segment.
class PlaceSearchPage extends StatelessWidget {
  const PlaceSearchPage({super.key, required this.target});

  final PlaceTarget target;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PlaceSearchBloc>(),
      child: PlaceSearchView(target: target),
    );
  }
}
