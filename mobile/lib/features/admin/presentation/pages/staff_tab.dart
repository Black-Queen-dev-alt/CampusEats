import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_bloc.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_event.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_state.dart';

class StaffTab extends StatelessWidget {
  const StaffTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StaffBloc>(),
      child: const _StaffForm(),
    );
  }
}

class _StaffForm extends StatefulWidget {
  const _StaffForm();

  @override
  State<_StaffForm> createState() => _StaffFormState();
}

class _StaffFormState extends State<_StaffForm> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _createStaff() {
    if (!_formKey.currentState!.validate()) return;

    final data = <String, dynamic>{
      'fullName': _fullNameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'role': 'personnel',
      if (_phoneController.text.trim().isNotEmpty)
        'phone': _phoneController.text.trim(),
    };

    context.read<StaffBloc>().add(StaffCreationRequested(data));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BlocConsumer<StaffBloc, StaffState>(
      listener: (context, state) {
        if (state is StaffCreationSuccess) {
          _formKey.currentState!.reset();
          _fullNameController.clear();
          _emailController.clear();
          _phoneController.clear();
          _passwordController.clear();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Le compte du personnel a été créé avec succès.',
              ),
              backgroundColor: colors.primary,
            ),
          );
        }

        if (state is StaffCreationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.failure.message),
              backgroundColor: colors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isCreating = state is StaffCreating;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.person_add_alt_1,
                          size: 42,
                          color: colors.primary,
                        ),
                        const SizedBox(height: AppSpacing.m),
                        Text(
                          'Créer un compte personnel',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.s),
                        Text(
                          'Renseignez les informations du membre du personnel.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.l),

                        // Nom complet
                        TextFormField(
                          controller: _fullNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nom complet',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 2) {
                              return 'Entrez un nom d’au moins 2 caractères.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.m),

                        // Adresse email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Adresse email',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            final emailRegex = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            );

                            if (!emailRegex.hasMatch(email)) {
                              return 'Entrez une adresse email valide.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.m),

                        // Téléphone
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Téléphone (facultatif)',
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.m),

                        // Mot de passe
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe provisoire',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.length < 8) {
                              return 'Le mot de passe doit contenir au moins 8 caractères.';
                            }
                            if (value.length > 128) {
                              return 'Le mot de passe est trop long.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.m),

                        // Rôle fixé à personnel
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.m),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusS,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.badge_outlined, color: colors.primary),
                              const SizedBox(width: AppSpacing.s + 4),
                              const Text(
                                'Rôle du compte : Personnel',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.l),

                        // Bouton de création
                        SizedBox(
                          width: double.infinity,
                          height: AppSpacing.buttonHeight,
                          child: ElevatedButton.icon(
                            onPressed: isCreating ? null : _createStaff,
                            icon: isCreating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.person_add),
                            label: Text(
                              isCreating
                                  ? 'Création en cours...'
                                  : 'Créer le compte',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
