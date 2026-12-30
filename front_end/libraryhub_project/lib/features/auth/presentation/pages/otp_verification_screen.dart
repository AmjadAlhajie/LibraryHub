import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:libraryhub/features/auth/presentation/widgets/auth_widgets.dart';

class OtpVerificationScreen extends StatefulWidget {
  final OtpCubit cubit;
  final String email;
  final int resendSeconds;
  final bool deliveryFailed;
  final String? successRoute;

  const OtpVerificationScreen({
    super.key,
    required this.cubit,
    required this.email,
    required this.resendSeconds,
    required this.deliveryFailed,
    this.successRoute,
  });

  @override
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _controllers =
      List.generate(6, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    if (widget.deliveryFailed) {
      widget.cubit.startDeliveryFailure(email: widget.email);
    } else {
      widget.cubit.start(
        resendSeconds: widget.resendSeconds,
        email: widget.email,
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _verify([String? code]) {
    final otp = code ??
        _controllers.map((controller) => controller.text).join();
    if (otp.length != 6) return;
    widget.cubit.verify(email: widget.email, otp: otp);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: BlocConsumer<OtpCubit, OtpState>(
        listener: (context, state) {
          if (state is OtpVerified) {
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => AlertDialog(
                title: Text('auth.verified'.tr()),
                content: Text(state.message),
                actions: [
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (widget.successRoute != null) {
                        Navigator.of(context).popUntil(
                          ModalRoute.withName(widget.successRoute!),
                        );
                      } else {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          Routes.loginScreen,
                          (_) => false,
                        );
                      }
                    },
                    child: Text(
                      widget.successRoute == null
                          ? 'auth.continue_sign_in'.tr()
                          : 'common.done'.tr(),
                    ),
                  ),
                ],
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is OtpLoading;
          final sent = state is OtpSent ? state : null;
          final failure = state is OtpFailure ? state.failure : null;

          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                const AuthPreferences(),
                    AuthHeader(
                  title: 'auth.otp_title'.tr(),
                  subtitle: 'auth.otp_subtitle'.tr(),
                    ),
                    SizedBox(height: 18.h),
                    Text(
                      widget.email,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    OtpInput(
                      controllers: _controllers,
                      onCompleted: _verify,
                    ),
                    if (sent?.message != null) ...[
                      SizedBox(height: 12.h),
                      AuthErrorMessage(
                        sent!.message!.tr(),
                      ),
                    ],
                    if (failure != null) ...[
                      SizedBox(height: 12.h),
                      AuthErrorMessage(failure.message),
                    ],
                    SizedBox(height: 20.h),
                    PrimaryButton(
                      label: 'auth.verify_email'.tr(),
                      loading: loading,
                      onPressed: () => _verify(),
                    ),
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: sent != null &&
                              sent.resendSeconds == 0 &&
                              !loading
                          ? () => widget.cubit.resend(email: widget.email)
                          : null,
                      child: Text(
                        sent != null && sent.resendSeconds > 0
                            ? 'auth.resend_in'.tr(
                                namedArgs: {
                                  'seconds': '${sent.resendSeconds}',
                                },
                              )
                            : 'auth.resend_otp'.tr(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
