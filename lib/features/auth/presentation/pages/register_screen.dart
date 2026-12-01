import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/avatar_seeds.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/validations/password_criteria_validations.dart';
import 'package:movies_app/core/validations/validations.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/core/widgets/custom_phone_field.dart';
import 'package:movies_app/core/widgets/custom_text_button.dart';
import 'package:movies_app/core/widgets/custom_text_field.dart';
import 'package:movies_app/core/widgets/lang_switch.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:movies_app/l10n/app_localizations.dart';
import 'package:phone_form_field/phone_form_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _nameController;
  late final PhoneController _phoneNumberController;
  late final TextEditingController _passwordConfirmController;
  late final PageController _pageController;
  late final FocusNode _passwordFocusNode;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _showPasswordCriteria = ValueNotifier<bool>(false);
  final ValueNotifier<String> _passwordText = ValueNotifier<String>('');

  late String _selectedAvatarSeed;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _nameController = TextEditingController();
    _phoneNumberController = PhoneController();
    _passwordConfirmController = TextEditingController();
    _pageController = PageController(viewportFraction: 0.35, initialPage: 0);
    _selectedAvatarSeed = AvatarSeeds.avatars.first;
    _passwordFocusNode = FocusNode();
    _passwordFocusNode.addListener(() {
      _showPasswordCriteria.value = _passwordFocusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneNumberController.dispose();
    _passwordConfirmController.dispose();
    _pageController.dispose();
    _passwordFocusNode.dispose();
    _showPasswordCriteria.dispose();
    _passwordText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.register)),
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            previous.feedbackId != current.feedbackId,
        listener: (context, state) {
          if (state.status == AuthStatus.error && state.errorMessage != null) {
            ToastHelper.showError(state.errorMessage!);
          } else if (state.status == AuthStatus.registered) {
            ToastHelper.showSuccess(l10n.accountCreatedSuccessfully);
            Navigator.pushReplacementNamed(context, RoutesManager.login);
          } else if (state.status == AuthStatus.authenticated) {
            ToastHelper.showSuccess(
              state.successMessage ?? l10n.welcomeBack,
            );
            Navigator.pushReplacementNamed(context, RoutesManager.mainScreen);
          }
        },
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 90,
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: AvatarSeeds.avatars.length,
                      onPageChanged: (index) {
                        setState(() {
                          _selectedAvatarSeed = AvatarSeeds.avatars[index];
                        });
                      },
                      itemBuilder: (context, index) {
                        final seed = AvatarSeeds.avatars[index];
                        final isSelected = seed == _selectedAvatarSeed;
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double value = 1.0;
                            if (_pageController.position.haveDimensions) {
                              value = (_pageController.page ?? 0) - index;
                              value = (1 - (value.abs() * 0.25)).clamp(
                                0.75,
                                1.0,
                              );
                            }
                            return Center(
                              child: Transform.scale(
                                scale: value,
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? ColorsManager.yellow
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: ColorsManager.yellow.withValues(
                                          alpha: 0.4,
                                        ),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                AvatarSeeds.getAvatarUrl(seed),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.person,
                                  color: ColorsManager.yellow,
                                  size: 36,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Swipe to choose your avatar',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _nameController,
                    validation: Validations.validateName,
                    hint: l10n.name,
                    prefixIcon: const Icon(Icons.perm_identity_outlined),
                  ),
                  const SizedBox(height: 23),
                  CustomTextField(
                    controller: _emailController,
                    validation: Validations.validateEmail,
                    hint: l10n.email,
                    prefixIcon: const Icon(Icons.email),
                  ),
                  const SizedBox(height: 23),
                  ValueListenableBuilder<bool>(
                    valueListenable: _showPasswordCriteria,
                    builder: (context, showCriteria, _) {
                      return ValueListenableBuilder<String>(
                        valueListenable: _passwordText,
                        builder: (context, password, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CustomTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                validation: Validations.validatePassword,
                                obscureText: true,
                                hint: l10n.password,
                                prefixIcon: const Icon(Icons.lock),
                                onChanged: (value) {
                                  _passwordText.value = value;
                                },
                              ),
                              if (showCriteria) ...[
                                const SizedBox(height: 12),
                                _buildPasswordCriteria(password),
                              ],
                            ],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordConfirmController,
                    validation: (value) =>
                        Validations.validatePasswordConfirmation(
                      value,
                      _passwordController.text,
                    ),
                    obscureText: true,
                    hint: l10n.confirmPassword,
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  const SizedBox(height: 16),
                  CustomPhoneField(controller: _phoneNumberController),
                  const SizedBox(height: 16),
                  CustomElevatedButton(
                    title: state.isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            l10n.createAccount,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                    onPressed: state.isLoading
                        ? null
                        : () {
                            if (_formKey.currentState?.validate() != true) {
                              return;
                            }
                            final phoneStr =
                                _phoneNumberController.value.international;
                            context.read<AuthCubit>().register(
                                  name: _nameController.text.trim(),
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim(),
                                  phoneNumber: phoneStr,
                                  avatarName: _selectedAvatarSeed,
                                );
                          },
                    backgroundColor: ColorsManager.yellow,
                  ),
                  const SizedBox(height: 23),
                  CustomElevatedButton(
                    title: state.isLoading
                        ? const CircularProgressIndicator()
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ImageIcon(
                                AssetImage(ImageAssets.googleLogo),
                                color: ColorsManager.black,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.signUpWithGoogle,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium!
                                    .copyWith(fontWeight: FontWeight.normal),
                              ),
                            ],
                          ),
                    onPressed: state.isLoading
                        ? null
                        : () {
                            final phoneStr =
                                _phoneNumberController.value.international;
                            if (phoneStr.isEmpty) {
                              ToastHelper.showError(l10n.invalidPhoneNumber);
                              return;
                            }
                            context
                                .read<AuthCubit>()
                                .signUpWithGoogle(phoneNumber: phoneStr);
                          },
                    backgroundColor: ColorsManager.yellow,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.alreadyHaveAccount),
                      CustomTextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            RoutesManager.login,
                          );
                        },
                        title: Text(
                          l10n.login,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Center(child: LangSwitch()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPasswordCriteria(String password) {
    final criteria = {
      'At least 8 characters':
          PasswordCriteriaValidations.hasMinLength(password),
      'One uppercase letter (A-Z)':
          PasswordCriteriaValidations.hasUppercase(password),
      'One lowercase letter (a-z)':
          PasswordCriteriaValidations.hasLowercase(password),
      'At least one number (0-9)':
          PasswordCriteriaValidations.hasNumber(password),
      'One special character (!@#\$&*~)':
          PasswordCriteriaValidations.hasSpecialCharacter(password),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: criteria.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Icon(
                entry.value ? Icons.check_circle : Icons.circle_outlined,
                size: 17,
                color: entry.value ? Colors.green : Colors.white54,
              ),
              const SizedBox(width: 8),
              Text(
                entry.key,
                style: TextStyle(
                  color: entry.value ? Colors.green : Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
