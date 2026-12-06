import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/loading_filled_button.dart';

/// Student profile screen (`/profile`).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) => sl<ProfileCubit>()..loadProfile(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: _onStateChanged,
          builder: (context, state) => switch (state.status) {
            ProfileStatus.initial || ProfileStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            ProfileStatus.failure => _ProfileErrorView(
              message: state.errorMessage ?? 'Could not load profile.',
              onRetry: () => context.read<ProfileCubit>().loadProfile(),
            ),
            ProfileStatus.success =>
              state.user == null
                  ? _ProfileErrorView(
                      message: 'No profile found.',
                      onRetry: () => context.read<ProfileCubit>().loadProfile(),
                    )
                  : _ProfileBody(
                      user: state.user!,
                      isSubmitting: state.isSubmitting,
                    ),
          },
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    if (state.isSignedOut) {
      context.go(AppRoutes.login);
      return;
    }
    final message = state.feedbackMessage ?? state.actionErrorMessage;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _ProfileErrorView extends StatelessWidget {
  const _ProfileErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({required this.user, required this.isSubmitting});

  final AppUser user;
  final bool isSubmitting;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.displayName);
  }

  @override
  void didUpdateWidget(covariant _ProfileBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.displayName != widget.user.displayName &&
        _nameController.text != widget.user.displayName) {
      _nameController.text = widget.user.displayName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _initialFor(AppUser user) {
    final name = user.displayName.trim();
    if (name.isNotEmpty) {
      return name[0].toUpperCase();
    }
    final email = user.email.trim();
    return email.isNotEmpty ? email[0].toUpperCase() : '?';
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<ProfileCubit>().saveDisplayName(_nameController.text);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileAvatar(initial: _initialFor(widget.user)),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      enabled: !widget.isSubmitting,
                      validator: AuthValidators.validateDisplayName,
                      decoration: const InputDecoration(
                        labelText: 'Display name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: widget.user.email,
                      enabled: false,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    LoadingFilledButton(
                      label: 'Save',
                      isLoading: widget.isSubmitting,
                      onPressed: _save,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: widget.isSubmitting
                          ? null
                          : () => context.read<ProfileCubit>().signOut(),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: CircleAvatar(
        radius: 36,
        backgroundColor: colors.primaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
