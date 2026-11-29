import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/auth/data/auth_repository.dart';
import 'package:campus_eats_mobile/features/auth/domain/user.dart';
import 'package:campus_eats_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_eats_mobile/features/auth/presentation/cubit/profile_cubit.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late MockAuthRepository repository;
  late MockAuthBloc authBloc;

  setUpAll(() {
    registerFallbackValue(XFile('profile.jpg'));
  });

  const updatedUser = User(
    id: 'user-1',
    email: 'awa@example.edu',
    fullName: 'Awa Traore',
    role: UserRole.etudiant,
  );

  setUp(() {
    repository = MockAuthRepository();
    authBloc = MockAuthBloc();
  });

  blocTest<ProfileCubit, ProfileState>(
    'updates the profile and notifies the authenticated user state',
    build: () {
      when(
        () => repository.updateProfile(
          fullName: 'Awa Traore',
          phone: '+221771234567',
        ),
      ).thenAnswer((_) async => updatedUser);
      when(
        () => authBloc.add(const UserUpdated(updatedUser)),
      ).thenAnswer((_) {});
      return ProfileCubit(repository: repository, authBloc: authBloc);
    },
    act: (cubit) =>
        cubit.saveProfile(fullName: ' Awa Traore ', phone: ' +221771234567 '),
    expect: () => [
      const ProfileState(status: ProfileStatus.saving),
      const ProfileState(
        status: ProfileStatus.saved,
        message: 'Profil mis à jour',
      ),
    ],
    verify: (_) {
      verify(
        () => repository.updateProfile(
          fullName: 'Awa Traore',
          phone: '+221771234567',
        ),
      ).called(1);
      verify(() => authBloc.add(const UserUpdated(updatedUser))).called(1);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'uploads a profile photo and updates the authenticated user',
    build: () {
      when(
        () => repository.uploadProfilePhoto(any()),
      ).thenAnswer((_) async => updatedUser);
      when(
        () => authBloc.add(const UserUpdated(updatedUser)),
      ).thenAnswer((_) {});
      return ProfileCubit(repository: repository, authBloc: authBloc);
    },
    act: (cubit) => cubit.uploadPhoto(XFile('profile.jpg')),
    expect: () => [
      const ProfileState(status: ProfileStatus.uploadingPhoto),
      const ProfileState(
        status: ProfileStatus.saved,
        message: 'Photo de profil mise à jour',
      ),
    ],
    verify: (_) {
      verify(() => repository.uploadProfilePhoto(any())).called(1);
      verify(() => authBloc.add(const UserUpdated(updatedUser))).called(1);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'rejects an empty name before calling the API',
    build: () => ProfileCubit(repository: repository, authBloc: authBloc),
    act: (cubit) => cubit.saveProfile(fullName: ' '),
    expect: () => [
      const ProfileState(
        status: ProfileStatus.failure,
        message: 'Le nom complet est requis',
        fieldErrors: {'fullName': 'Le nom complet est requis'},
      ),
    ],
    verify: (_) {
      verifyNever(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          phone: any(named: 'phone'),
        ),
      );
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'shows field-level validation failures returned by the API',
    build: () {
      when(
        () => repository.updateProfile(fullName: 'Awa Traore', phone: null),
      ).thenThrow(
        const ValidationFailure(
          'Données invalides',
          fieldErrors: {'fullName': 'Nom refusé'},
        ),
      );
      return ProfileCubit(repository: repository, authBloc: authBloc);
    },
    act: (cubit) => cubit.saveProfile(fullName: 'Awa Traore'),
    expect: () => [
      const ProfileState(status: ProfileStatus.saving),
      const ProfileState(
        status: ProfileStatus.failure,
        message: 'Données invalides',
        fieldErrors: {'fullName': 'Nom refusé'},
      ),
    ],
  );
}
