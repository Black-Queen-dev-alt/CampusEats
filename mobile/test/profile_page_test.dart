import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/storage/secure_token_storage.dart';
import 'package:campus_eats_mobile/features/auth/data/auth_repository.dart';
import 'package:campus_eats_mobile/features/auth/domain/user.dart';
import 'package:campus_eats_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_eats_mobile/features/profile/presentation/pages/profile_page.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSecureTokenStorage extends Mock implements SecureTokenStorage {}

void main() {
  const user = User(
    id: 'user-1',
    email: 'awa@example.edu',
    fullName: 'Awa Traore',
    role: UserRole.etudiant,
    phone: '+221771234567',
  );

  late MockAuthRepository repository;
  late MockSecureTokenStorage tokenStorage;
  late AuthBloc authBloc;

  setUp(() async {
    await getIt.reset();
    repository = MockAuthRepository();
    tokenStorage = MockSecureTokenStorage();
    getIt.registerSingleton<AuthRepository>(repository);

    when(
      () => repository.login(email: 'awa@example.edu', password: 'password'),
    ).thenAnswer(
      (_) async => const AuthSession(
        user: user,
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      ),
    );
    when(
      () => tokenStorage.saveAccessToken('access-token'),
    ).thenAnswer((_) async {});
    when(
      () => tokenStorage.saveRefreshToken('refresh-token'),
    ).thenAnswer((_) async {});

    authBloc = AuthBloc(repository: repository, tokenStorage: tokenStorage);
    final authenticated = authBloc.stream.firstWhere(
      (state) => state is Authenticated,
    );
    authBloc.add(
      const LoginRequested(email: 'awa@example.edu', password: 'password'),
    );
    await authenticated;
  });

  tearDown(() async {
    await authBloc.close();
    await getIt.reset();
  });

  testWidgets('shows profile details before opening the edit form', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: authBloc,
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Awa Traore'), findsOneWidget);
    expect(find.text('awa@example.edu'), findsOneWidget);
    expect(find.text('+221771234567'), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    expect(find.text('Enregistrer'), findsNothing);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    expect(find.text('Enregistrer'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Nom complet'), findsOneWidget);

    await tester.ensureVisible(find.text('Annuler'));
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Modifier'), findsOneWidget);
    expect(find.text('Enregistrer'), findsNothing);
  });
}
