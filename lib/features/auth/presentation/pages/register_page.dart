import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/di/injection.dart';
import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_state.dart';
import 'package:study_budy_exam/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:study_budy_exam/features/auth/presentation/widgets/brand_logo.dart';
import 'package:study_budy_exam/features/auth/presentation/widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.cubit});

  final RegisterCubit? cubit;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => widget.cubit ?? sl<RegisterCubit>(),
      child: Scaffold(
        body: BlocConsumer<RegisterCubit, RegisterState>(
          listener: (context, state) {
            if (state.status == RegisterStatus.success) {
              context.go(AppRoutes.subjects);
            } else if (state.status == RegisterStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            final isLoading = state.status == RegisterStatus.loading;
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _RegisterHeader(),
                        const SizedBox(height: 24),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AuthTextField(
                                  label: 'Name',
                                  hint: 'Maya Lin',
                                  icon: Icons.person_outline,
                                  controller: _nameController,
                                  errorText: state.fieldErrors['name'],
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  label: 'Email',
                                  hint: 'you@university.edu',
                                  icon: Icons.mail_outline,
                                  controller: _emailController,
                                  errorText: state.fieldErrors['email'],
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  label: 'Password',
                                  hint: 'Create a password',
                                  icon: Icons.lock_outline,
                                  controller: _passwordController,
                                  errorText: state.fieldErrors['password'],
                                  obscureText: true,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  label: 'Confirm password',
                                  hint: 'Re-enter your password',
                                  icon: Icons.lock_reset_outlined,
                                  controller: _confirmController,
                                  errorText:
                                      state.fieldErrors['confirmPassword'],
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                ),
                                const SizedBox(height: 24),
                                PrimaryButton(
                                  label: 'Create account',
                                  isLoading: isLoading,
                                  onPressed: () =>
                                      context.read<RegisterCubit>().register(
                                        name: _nameController.text,
                                        email: _emailController.text,
                                        password: _passwordController.text,
                                        confirmPassword:
                                            _confirmController.text,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Already have an account?',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    TextButton(
                                      onPressed: isLoading
                                          ? null
                                          : () => context.go(AppRoutes.login),
                                      child: const Text('Sign in'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const BrandLogo(size: 48),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create account', style: theme.textTheme.headlineLarge),
              Text(
                'Start organizing notes with Gemini AI',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
