import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/onboarding/presentation/cubit/onboarding_cubit.dart';

class OnboardingScreen extends StatefulWidget {
  final OnboardingCubit cubit;

  const OnboardingScreen({super.key, required this.cubit});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    widget.cubit.restore();
  }

  void _finish() {
    if (_navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacementNamed(Routes.loginScreen);
    unawaited(widget.cubit.complete());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: BlocListener<OnboardingCubit, OnboardingState>(
        listener: (context, state) {
          if (!state.loading && state.completed && !_navigated) {
            _navigated = true;
            Navigator.of(context).pushReplacementNamed(Routes.loginScreen);
          }
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: AppColors.navyDark,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: AppColors.navyDark,
            body: LayoutBuilder(
              builder: (context, constraints) {
                final screenHeight = constraints.maxHeight;
                final maxLogoWidth = constraints.maxWidth * 0.9;
                final maxLogoHeight = screenHeight * 0.4;
                final logoWidth = math.min(maxLogoWidth, maxLogoHeight * 1.5);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/onboarding_images/background_onboarding_screen.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x55051627),
                              Color(0x18051627),
                              Color(0x42051627),
                            ],
                            stops: [0, 0.53, 1],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: screenHeight * 0.21,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Image.asset(
                          'assets/images/onboarding_images/icon_for_onboarding_screen.png',
                          width: logoWidth,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: math.max(18.h, screenHeight * 0.045),
                      child: BlocBuilder<OnboardingCubit, OnboardingState>(
                        builder: (context, state) {
                          if (state.loading || state.completed) {
                            return const SizedBox.shrink();
                          }

                          return Center(
                            child: Semantics(
                              button: true,
                              label: 'onboarding.get_started'.tr(),
                              child: InkWell(
                                key: const ValueKey('onboarding_get_started'),
                                onTap: _finish,
                                customBorder: const CircleBorder(),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 8.h,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 58.r,
                                        height: 58.r,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.navyDark.withValues(
                                            alpha: 0.48,
                                          ),
                                          border: Border.all(
                                            color: AppColors.cyan,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.cyan.withValues(
                                                alpha: 0.28,
                                              ),
                                              blurRadius: 18.r,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.cyan,
                                          size: 28.r,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'onboarding.get_started'.tr(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          shadows: const [
                                            Shadow(
                                              color: Colors.black87,
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
