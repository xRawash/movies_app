import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/validations/validations.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/core/widgets/custom_text_button.dart';
import 'package:movies_app/core/widgets/custom_text_field.dart';
import 'package:movies_app/core/widgets/lang_switch.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:movies_app/l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            previous.feedbackId != current.feedbackId,
        listener: (context, state) {
          if (state.status == AuthStatus.error && state.errorMessage != null) {
            ToastHelper.showError(state.errorMessage!);
          } else if (state.status == AuthStatus.authenticated) {
            ToastHelper.showSuccess(l10n.loggedInSuccessfully);
            Navigator.pushReplacementNamed(context, RoutesManager.mainScreen);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image(image: AssetImage(ImageAssets.logo)),
                    ),
                    CustomTextField(
                      controller: _emailController,
                      validation: Validations.validateEmail,
                      hint: l10n.email,
                      prefixIcon: const Icon(Icons.email),
                    ),
                    const SizedBox(height: 23),
                    CustomTextField(
                      controller: _passwordController,
                      validation: Validations.validatePassword,
                      obscureText: true,
                      hint: l10n.password,
                      prefixIcon: const Icon(Icons.lock),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: CustomTextButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            RoutesManager.forgetPassword,
                          );
                        },
                        title: Text(
                          l10n.forgetPassword,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                    CustomElevatedButton(
                      title: state.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              l10n.login,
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
                              context.read<AuthCubit>().login(
                                    email: _emailController.text.trim(),
                                    password: _passwordController.text.trim(),
                                  );
                            },
                      backgroundColor: ColorsManager.yellow,
                    ),
                    const SizedBox(height: 23),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l10n.dontHaveAccount),
                        CustomTextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              RoutesManager.register,
                            );
                          },
                          title: Text(
                            l10n.createOne,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            indent: 40,
                            color: ColorsManager.yellow,
                            thickness: 1,
                            height: 2,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'OR',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(fontSize: 15),
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            endIndent: 40,
                            color: ColorsManager.yellow,
                            thickness: 1,
                            height: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                                  l10n.loginWithGoogle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium!
                                      .copyWith(fontWeight: FontWeight.normal),
                                ),
                              ],
                            ),
                      onPressed: state.isLoading
                          ? null
                          : () => context.read<AuthCubit>().loginWithGoogle(),
                      backgroundColor: ColorsManager.yellow,
                    ),
                    const SizedBox(height: 16),
                    const Center(child: LangSwitch()),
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
