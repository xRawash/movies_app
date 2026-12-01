import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/validations/validations.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/core/widgets/custom_text_field.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:movies_app/l10n/app_localizations.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  late final TextEditingController _emailController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: Text(l10n.forgetPassword)),
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            previous.feedbackId != current.feedbackId,
        listener: (context, state) {
          if (state.status == AuthStatus.error && state.errorMessage != null) {
            ToastHelper.showError(state.errorMessage!);
          } else if (state.status == AuthStatus.passwordResetSent) {
            ToastHelper.showSuccess(
              state.successMessage ?? 'Email sent successfully',
            );
            Navigator.pop(context);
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
                    Image(image: AssetImage(ImageAssets.forgetPassword)),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: _emailController,
                      validation: Validations.validateEmail,
                      hint: l10n.email,
                      prefixIcon: const Icon(Icons.email),
                    ),
                    const SizedBox(height: 40),
                    CustomElevatedButton(
                      title: state.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              l10n.verifyEmail,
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
                              context.read<AuthCubit>().resetPassword(
                                    email: _emailController.text.trim(),
                                  );
                            },
                      backgroundColor: ColorsManager.yellow,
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
