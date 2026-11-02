import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:rydr/features/onboarding/presentation/widgets/book_slide_visual.dart';
import 'package:rydr/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:rydr/features/onboarding/presentation/widgets/onboarding_slide.dart';
import 'package:rydr/features/onboarding/presentation/widgets/onboarding_top_bar.dart';
import 'package:rydr/features/onboarding/presentation/widgets/pay_slide_visual.dart';
import 'package:rydr/features/onboarding/presentation/widgets/track_slide_visual.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OnboardingCubit>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: BlocBuilder<OnboardingCubit, OnboardingState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.sm),
                OnboardingTopBar(
                  skipHidden: state.isLastPage,
                  onSkip: cubit.completeRequested,
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: cubit.pageChanged,
                    children: [
                      OnboardingSlide(
                        visual: const BookSlideVisual(),
                        title: l10n.onboardingBookTitle,
                        body: l10n.onboardingBookBody,
                      ),
                      OnboardingSlide(
                        visual: const TrackSlideVisual(),
                        title: l10n.onboardingTrackTitle,
                        body: l10n.onboardingTrackBody,
                      ),
                      OnboardingSlide(
                        visual: const PaySlideVisual(),
                        title: l10n.onboardingPayTitle,
                        body: l10n.onboardingPayBody,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                OnboardingPageIndicator(
                  current: state.pageIndex,
                  count: OnboardingState.pageCount,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: state.isLastPage
                      ? l10n.onboardingGetStarted
                      : l10n.onboardingNext,
                  trailingIcon: state.isLastPage ? null : Icons.arrow_forward,
                  isLoading: state.status == OnboardingStatus.completing,
                  onPressed: state.isLastPage ? cubit.completeRequested : _next,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
