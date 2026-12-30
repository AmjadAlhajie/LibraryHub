import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:libraryhub/features/auth/presentation/widgets/auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  final AuthCubit cubit;

  const SignUpScreen({super.key, required this.cubit});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _accepted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('auth.terms_required'.tr())));
      return;
    }

    widget.cubit.register(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
      password: _passwordController.text,
      passwordConfirmation: _confirmController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is RegistrationPending) {
            Navigator.of(context).pushReplacementNamed(
              Routes.otpScreen,
              arguments: {
                'email': state.response.email,
                'resendSeconds': state.response.resendAvailableInSeconds ?? 60,
                'deliveryFailed':
                    state.response.status == 'email_delivery_failed',
              },
            );
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          final failure = state is Unauthenticated ? state.failure : null;

          return Scaffold(
            backgroundColor: AppColors.pale,
            body: Stack(
              fit: StackFit.expand,
              children: [
              Positioned.fill(
                child: Theme.of(context).brightness == Brightness.light
                    ? Image.asset(
                        'assets/images/auth/signup/auth_background.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      )
                    : const ColoredBox(color: AppColors.navyDark),
              ),
                SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(26.w, 10.h, 26.w, 20.h),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        const AuthPreferences(),
                          AuthHeader(
                            title: 'auth.create_account'.tr(),
                            subtitle: 'auth.sign_up_subtitle'.tr(),
                            logoAsset: 'assets/images/auth/signup/auth_icon.png',
                            logoWidth: 140.w,
                            logoHeight: 92.h,
                            showBrandName: false,
                          ),
                          SizedBox(height: 12.h),
                          AuthField(
                            controller: _nameController,
                            label: 'auth.full_name'.tr(),
                            icon: Icons.person_outline,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'auth.name_required'.tr()
                                : null,
                          ),
                          SizedBox(height: 10.h),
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
                          SizedBox(height: 10.h),
                          AuthField(
                            controller: _emailController,
                            label: 'auth.email'.tr(),
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'auth.email_required'.tr();
                              }
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())) {
                                return 'auth.email_invalid'.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 10.h),
                          AuthField(
                            controller: _passwordController,
                            label: 'auth.password'.tr(),
                            icon: Icons.lock_outline,
                            obscureText: _obscurePassword,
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'auth.password_required'.tr();
                              }
                              if (value.length < 8) {
                                return 'auth.password_minimum'.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 10.h),
                          AuthField(
                            controller: _confirmController,
                            label: 'auth.confirm_password'.tr(),
                            icon: Icons.lock_outline,
                            obscureText: _obscureConfirmation,
                            textInputAction: TextInputAction.done,
                            suffix: IconButton(
                              onPressed: () => setState(
                                () => _obscureConfirmation =
                                    !_obscureConfirmation,
                              ),
                              icon: Icon(
                                _obscureConfirmation
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                            validator: (value) =>
                                value != _passwordController.text
                                ? 'auth.password_mismatch'.tr()
                                : null,
                          ),
                          SizedBox(height: 6.h),
                          CheckboxListTile(
                            value: _accepted,
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (value) =>
                                setState(() => _accepted = value ?? false),
                            title: Text('auth.terms_acceptance'.tr()),
                          ),
                          if (failure != null) ...[
                            AuthErrorMessage(failure.message),
                            SizedBox(height: 10.h),
                          ],
                          PrimaryButton(
                            label: 'auth.signup'.tr(),
                            loading: loading,
                            onPressed: _submit,
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('auth.have_account'.tr()),
                          ),
                          SizedBox(height: 12.h),
                        ],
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
