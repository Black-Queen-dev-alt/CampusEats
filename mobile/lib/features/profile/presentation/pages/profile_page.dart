import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_colors.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/core/widgets/app_button.dart';
import 'package:campus_eats_mobile/core/widgets/app_text_field.dart';
import 'package:campus_eats_mobile/features/auth/data/auth_repository.dart';
import 'package:campus_eats_mobile/features/auth/domain/user.dart';
import 'package:campus_eats_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_eats_mobile/features/auth/presentation/cubit/profile_cubit.dart';

String roleLabel(UserRole role) => switch (role) {
  UserRole.etudiant => 'Étudiant',
  UserRole.personnel => 'Personnel',
  UserRole.admin => 'Administrateur',
};

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.title = 'Mon profil'});

  final String title;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! Authenticated) return const SizedBox.shrink();

    return BlocProvider(
      create: (_) => ProfileCubit(
        repository: getIt<AuthRepository>(),
        authBloc: context.read<AuthBloc>(),
      ),
      child: _ProfileView(user: authState.user, title: title),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({required this.user, required this.title});

  final User user;
  final String title;

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.user.fullName,
  );
  late final TextEditingController _phoneCtrl = TextEditingController(
    text: widget.user.phone ?? '',
  );

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1400,
      );
      if (photo != null && mounted) {
        await context.read<ProfileCubit>().uploadPhoto(photo);
      }
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ouvrir la galerie photo.')),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Vous devrez vous reconnecter pour commander.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = widget.user;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primary,
                  backgroundImage: user.photoUrl == null
                      ? null
                      : NetworkImage(user.photoUrl!),
                  child: user.photoUrl == null
                      ? Text(
                          _initials(user.fullName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) => Center(
                  child: OutlinedButton.icon(
                    onPressed: state.status == ProfileStatus.uploadingPhoto
                        ? null
                        : _pickProfilePhoto,
                    icon: state.status == ProfileStatus.uploadingPhoto
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      user.photoUrl == null
                          ? 'Ajouter une photo'
                          : 'Modifier la photo',
                    ),
                  ),
                ),
              ),
              Text(
                'Photo JPG, PNG ou WEBP (5 Mo maximum).',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.s),
              Center(
                child: Chip(
                  label: Text(roleLabel(user.role)),
                  backgroundColor: AppColors.primaryLight,
                  side: BorderSide.none,
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              BlocConsumer<ProfileCubit, ProfileState>(
                listener: (context, state) {
                  if (state.status == ProfileStatus.saved ||
                      (state.status == ProfileStatus.failure &&
                          state.fieldErrors.isEmpty)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message ?? '')),
                    );
                  }
                },
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      labelText: 'Nom complet',
                      controller: _nameCtrl,
                      errorText: state.fieldErrors['fullName'],
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: AppSpacing.m),
                    AppTextField(
                      labelText: 'Téléphone',
                      controller: _phoneCtrl,
                      errorText: state.fieldErrors['phone'],
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    AppButton(
                      label: 'Enregistrer',
                      isLoading: state.status == ProfileStatus.saving,
                      onPressed: () => context.read<ProfileCubit>().saveProfile(
                        fullName: _nameCtrl.text,
                        phone: _phoneCtrl.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Se déconnecter',
                icon: Icons.logout,
                variant: AppButtonVariant.outlined,
                onPressed: _confirmLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
