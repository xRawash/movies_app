import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/avatar_seeds.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/validations/validations.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/core/widgets/custom_phone_field.dart';
import 'package:movies_app/core/widgets/custom_text_button.dart';
import 'package:movies_app/core/widgets/custom_text_field.dart';
import 'package:movies_app/core/widgets/lang_switch.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/profile/presentation/cubit/update_profile_cubit.dart';
import 'package:movies_app/l10n/app_localizations.dart';
import 'package:phone_form_field/phone_form_field.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  late final TextEditingController _nameController;
  late final PhoneController _phoneController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().state.user;
    _nameController = TextEditingController(text: user?.name ?? '');

    PhoneNumber? parsedPhone;
    if (user != null && user.phone.isNotEmpty) {
      try {
        parsedPhone = PhoneNumber.parse(user.phone);
      } catch (_) {
        parsedPhone = null;
      }
    }

    _phoneController = PhoneController(
      initialValue:
          parsedPhone ?? const PhoneNumber(isoCode: IsoCode.EG, nsn: ''),
    );

    if (user != null) {
      context.read<UpdateProfileCubit>().initAvatarSeed(user.avatarName);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDeleteAccount() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ColorsManager.darkGrey,
        title: const Text(
          'Delete account?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This action cannot be undone. Are you sure you want to delete your account?',
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actionsPadding: const EdgeInsets.all(16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;
    context.read<UpdateProfileCubit>().deleteAccount();
  }

  void _showAvatarPicker(UpdateProfileCubit cubit) {
    showModalBottomSheet<void>(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorsManager.darkGrey,
          borderRadius: BorderRadius.circular(24),
        ),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: AvatarSeeds.avatars.length,
          itemBuilder: (context, index) => InkWell(
            onTap: () {
              cubit.changeAvatarSeed(AvatarSeeds.avatars[index]);
              Navigator.pop(sheetContext);
            },
            child: Container(
              margin: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  width: 3,
                  color: ColorsManager.yellow,
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  AvatarSeeds.getAvatarUrl(AvatarSeeds.avatars[index]),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.person,
                    color: ColorsManager.yellow,
                    size: 36,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = context.watch<AuthCubit>().state.user;

    return BlocConsumer<UpdateProfileCubit, UpdateProfileState>(
      listenWhen: (previous, current) =>
          previous.feedbackId != current.feedbackId,
      listener: (context, state) {
        if (state.status == UpdateProfileStatus.updated) {
          if (state.updatedUser != null) {
            context.read<AuthCubit>().updateUser(state.updatedUser!);
          }
          Navigator.pop(context);
        } else if (state.status == UpdateProfileStatus.deleted) {
          context.read<AuthCubit>().clearUser();
          Navigator.pushNamedAndRemoveUntil(
            context,
            RoutesManager.login,
            (_) => false,
          );
        } else if (state.status == UpdateProfileStatus.error &&
            state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(title: Text(l10n.updateProfile), centerTitle: true),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () =>
                      _showAvatarPicker(context.read<UpdateProfileCubit>()),
                  child: SizedBox(
                    width: 150,
                    height: 150,
                    child: CircleAvatar(
                      child: Image.network(
                        AvatarSeeds.getAvatarUrl(state.avatarSeed),
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.person, size: 48),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      CustomTextField(
                        validation: Validations.validateName,
                        controller: _nameController,
                        hint: '',
                        prefixIcon: const Icon(Icons.person),
                      ),
                      const SizedBox(height: 20),
                      CustomPhoneField(
                        controller: _phoneController,
                        hint: l10n.phone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ColorsManager.darkGrey,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text(
                        l10n.language,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const Spacer(),
                      const LangSwitch(),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Align(
                  alignment: Alignment.centerLeft,
                  child: CustomTextButton(
                    title: Text(
                      l10n.resetPassword,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        RoutesManager.forgetPassword,
                      );
                    },
                  ),
                ),
                const Spacer(),
                CustomElevatedButton(
                  title: state.isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          l10n.deleteAccount,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                  onPressed: state.isLoading ? null : _confirmAndDeleteAccount,
                  backgroundColor: ColorsManager.red,
                ),
                const SizedBox(height: 19),
                CustomElevatedButton(
                  title: state.isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          l10n.updateAccount,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                  onPressed: state.isLoading || currentUser == null
                      ? null
                      : () {
                          if (_formKey.currentState?.validate() != true) return;
                          context.read<UpdateProfileCubit>().updateAccount(
                                currentUser: currentUser,
                                newName: _nameController.text.trim(),
                                newPhone: _phoneController.value.international,
                              );
                        },
                  backgroundColor: ColorsManager.yellow,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
