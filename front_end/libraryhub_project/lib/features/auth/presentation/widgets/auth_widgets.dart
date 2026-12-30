import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/di/injection.dart';
import 'package:libraryhub/core/theme/theme_cubit.dart';
import 'package:libraryhub/core/theme/app_theme.dart';

class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final TextInputAction textInputAction;

  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.suffix,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        suffixIcon: suffix,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: loading
            ? SizedBox(
                width: 22.r,
                height: 22.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : Text(
                label,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}

class AuthErrorMessage extends StatelessWidget {
  final String message;

  const AuthErrorMessage(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        message,
        style: TextStyle(color: theme.colorScheme.error, fontSize: 13.sp),
      ),
    );
  }
}

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String logoAsset;
  final double? logoWidth;
  final double? logoHeight;
  final bool showBrandName;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.logoAsset = 'assets/icons/launcher_icon.png',
    this.logoWidth,
    this.logoHeight,
    this.showBrandName = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(height: 18.h),
        Image.asset(
          logoAsset,
          width: logoWidth ?? 72.r,
          height: logoHeight ?? 72.r,
          fit: BoxFit.contain,
        ),
        if (showBrandName) ...[
          SizedBox(height: 10.h),
          Text(
            'LibraryHub',
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
        SizedBox(height: 12.h),
        Text(
          title,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }
}

class OtpInput extends StatelessWidget {
  final List<TextEditingController> controllers;
  final ValueChanged<String> onCompleted;

  const OtpInput({
    super.key,
    required this.controllers,
    required this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48.r,
          height: 52.r,
          child: TextField(
            controller: controllers[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                FocusScope.of(context).nextFocus();
              }
              final code = controllers.map((item) => item.text).join();
              if (code.length == 6) {
                onCompleted(code);
              }
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class AuthPreferences extends StatelessWidget {
  const AuthPreferences({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          tooltip: 'settings.switch_language'.tr(),
          onPressed: () => context.setLocale(
            context.locale.languageCode == 'en'
                ? const Locale('ar')
                : const Locale('en'),
          ),
          icon: const Icon(Icons.language_rounded),
        ),
        IconButton(
          tooltip: 'settings.switch_theme'.tr(),
          onPressed: () => getIt<ThemeCubit>().setMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          ),
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    );
  }
}
