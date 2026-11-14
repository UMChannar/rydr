import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_motion.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_actions.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_header.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_route.dart';

/// The bottom sheet for the request on screen: countdown, fare, route and the
/// Accept and Decline buttons. Empty when no request is on screen.
class IncomingRequestSheet extends StatelessWidget {
  const IncomingRequestSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IncomingRequestBloc, IncomingRequestState>(
      builder: (context, state) {
        final ride = state.current;
        if (ride == null) return const SizedBox.shrink();
        final bloc = context.read<IncomingRequestBloc>();
        return Material(
          color: context.appColors.surface,
          elevation: AppSizes.sheetElevation,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.sizeOf(context).height *
                    AppSizes.tripSheetCollapsedMax,
              ),
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppMotion.contentSwitch,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.passthrough,
                  alignment: Alignment.bottomCenter,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, animation) => IgnorePointer(
                  ignoring: child.key != ValueKey(ride.id),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: KeyedSubtree(
                  key: ValueKey(ride.id),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                IncomingRequestHeader(
                                  ride: ride,
                                  secondsLeft: state.secondsLeft,
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                IncomingRequestRoute(
                                  pickup: ride.pickup,
                                  dropoff: ride.dropoff,
                                  pickupDistanceMeters:
                                      state.pickupDistanceMeters,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        IncomingRequestActions(
                          rideId: ride.id,
                          isSubmitting: state.isSubmitting,
                          onAccept: () => bloc.add(
                            IncomingRequestAccepted(rideId: ride.id),
                          ),
                          onDecline: () => bloc.add(
                            IncomingRequestDeclined(rideId: ride.id),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
