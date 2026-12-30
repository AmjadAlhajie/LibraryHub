import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:libraryhub/core/routing/routes.dart';
import 'package:libraryhub/core/theme/app_theme.dart';
import 'package:libraryhub/features/library/presentation/cubit/profile_cubit.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_components.dart';
import 'package:libraryhub/features/library/presentation/widgets/library_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatefulWidget {
  final ProfileCubit cubit;

  const ProfileScreen({super.key, required this.cubit});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final profile = widget.cubit.state.profile;
    if (profile == null) {
      widget.cubit.load();
    } else {
      _emailController.text = profile.email ?? '';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _updateEmail() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('auth.email_invalid'.tr())));
      return;
    }
    final verification = await widget.cubit.updateEmail(email);
    if (!mounted) return;
    if (widget.cubit.state.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.cubit.state.error!)));
      return;
    }
    if (verification != null) {
      Navigator.of(context).pushNamed(
        Routes.otpScreen,
        arguments: {
          'email': verification.email,
          'resendSeconds': verification.resendSeconds ?? 60,
          'deliveryFailed': verification.status == 'email_delivery_failed',
          'successRoute': Routes.profileScreen,
        },
      );
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('profile.email_saved'.tr())));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>.value(
      value: widget.cubit,
      child: LibraryScaffold(
        title: 'profile.title',
        selectedRoute: Routes.profileScreen,
        showBottomNavigation: false,
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final profile = state.profile;
            if (state.loading && profile == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && profile == null) {
              return LibraryErrorView(
                message: state.error!,
                onRetry: widget.cubit.load,
              );
            }
            if (profile == null) {
              return LibraryEmptyView(
                message: 'common.not_available'.tr(),
                icon: Icons.person_outline_rounded,
              );
            }
            if (_emailController.text != (profile.email ?? '')) {
              _emailController.text = profile.email ?? '';
            }
            return ListView(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 48.r,
                    backgroundColor: AppColors.cyan.withValues(alpha: 0.14),
                    child: profile.imageUrl.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              profile.imageUrl,
                              width: 96.r,
                              height: 96.r,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.person_rounded,
                                color: AppColors.teal,
                                size: 48.r,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.person_rounded,
                            color: AppColors.teal,
                            size: 48.r,
                          ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  profile.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 22.h),
                _ProfileField(
                  icon: Icons.person_outline_rounded,
                  label: 'profile.name'.tr(),
                  value: profile.name,
                ),
                _ProfileField(
                  icon: Icons.phone_outlined,
                  label: 'profile.phone'.tr(),
                  value: profile.phone,
                ),
                SizedBox(height: 8.h),
                Text(
                  'profile.email'.tr(),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 7.h),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'profile.email_hint'.tr(),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'profile.email_verification_required'.tr(),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
                SizedBox(height: 14.h),
                FilledButton(
                  onPressed: state.loading ? null : _updateEmail,
                  child: state.loading
                      ? SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text('profile.edit_email'.tr()),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10.h),
      child: ListTile(
        leading: Icon(icon, color: AppColors.teal),
        title: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
        subtitle: Text(
          value.isEmpty ? 'common.not_available'.tr() : value,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
