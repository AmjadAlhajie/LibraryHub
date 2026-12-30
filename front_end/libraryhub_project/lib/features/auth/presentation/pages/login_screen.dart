import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  final AuthCubit cubit;

  const LoginScreen({super.key, required this.cubit});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    widget.cubit.restoreSession();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.cubit.login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            Navigator.of(context)
                .pushReplacementNamed(Routes.customerHomeScreen);
          }
          if (state is Unauthenticated &&
              state.failure?.status == 'email_not_verified') {
            Navigator.of(context).pushNamed(
              Routes.otpScreen,
              arguments: {
                'email': state.failure?.email ?? '',
                'resendSeconds': 60,
                'deliveryFailed': false,
              },
            );
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          final failure = state is Unauthenticated ? state.failure : null;
          final message = state is Unauthenticated ? state.message : null;

          return Scaffold(
            backgroundColor: AppColors.pale,
            body: Stack(
              fit: StackFit.expand,
              children: [
              Positioned.fill(
                child: Theme.of(context).brightness == Brightness.light
                    ? Image.asset(
                        'assets/images/auth/login/auth_background.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      )
                    : const ColoredBox(color: AppColors.navyDark),
              ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(26.w, 10.h, 26.w, 20.h),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight > 30.h
                              ? constraints.maxHeight - 30.h
                              : 0,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const AuthPreferences(),
                              AuthHeader(
                                title: 'auth.welcome_back'.tr(),
                                subtitle: 'auth.sign_in_subtitle'.tr(),
                                logoAsset: 'assets/images/auth/login/auth_icon.png',
                                logoWidth: 152.w,
                                logoHeight: 101.h,
                                showBrandName: false,
                              ),
                              SizedBox(height: 24.h),
                              AuthField(
                                controller: _phoneController,
                                label: 'auth.phone'.tr(),
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'auth.phone_required'.tr()
                                    : null,
                              ),
                              SizedBox(height: 14.h),
                              AuthField(
                                controller: _passwordController,
                                label: 'auth.password'.tr(),
                                icon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                suffix: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'auth.password_required'.tr()
                                    : null,
                              ),
                              if (failure != null) ...[
                                SizedBox(height: 12.h),
                                AuthErrorMessage(failure.message),
                              ],
                              if (message != null) ...[
                                SizedBox(height: 12.h),
                                AuthErrorMessage(message),
                              ],
                              SizedBox(height: 22.h),
                              PrimaryButton(
                                label: 'auth.login'.tr(),
                                loading: loading,
                                onPressed: _submit,
                              ),
                              SizedBox(height: 12.h),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pushNamed(Routes.signUpScreen),
                                child: Text('auth.no_account'.tr()),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
