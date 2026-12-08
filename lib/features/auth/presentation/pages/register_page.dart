import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_password_field.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/loading_filled_button.dart';

/// Student account creation screen (`/register`).
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RegisterCubit>(
      create: (_) => sl<RegisterCubit>(),
      child: BlocListener<RegisterCubit, RegisterState>(
        listener: (context, state) {
          if (state.status == RegisterStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          } else if (state.status == RegisterStatus.success) {
            context.go(AppRoutes.subjects);
          }
        },
        child: const AuthScaffold(
          title: 'Create account',
          subtitle: 'Organize your course notes and study faster with AI.',
          showBackButton: true,
          child: _RegisterForm(),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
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

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<RegisterCubit>().register(
      displayName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            validator: AuthValidators.validateDisplayName,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: AuthValidators.validateEmail,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          AuthPasswordField(
            controller: _passwordController,
            labelText: 'Password',
            textInputAction: TextInputAction.next,
            validator: AuthValidators.validatePassword,
          ),
          const SizedBox(height: 16),
          AuthPasswordField(
            controller: _confirmController,
            labelText: 'Confirm password',
            validator: (value) => AuthValidators.validateConfirmPassword(
              value,
              _passwordController.text,
            ),
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          BlocBuilder<RegisterCubit, RegisterState>(
            builder: (context, state) {
              return LoadingFilledButton(
                label: 'Create account',
                isLoading: state.status == RegisterStatus.loading,
                onPressed: _submit,
              );
            },
          ),
          const SizedBox(height: 12),
          const _SignInPromptRow(),
        ],
      ),
    );
  }
}

class _SignInPromptRow extends StatelessWidget {
  const _SignInPromptRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Already have an account?'),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}
