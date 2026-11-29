import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/admin/data/staff_remote_data_source.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_bloc.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_event.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/staff_state.dart';

class MockStaffRemoteDataSource extends Mock implements StaffRemoteDataSource {}

void main() {
  late MockStaffRemoteDataSource remote;

  setUp(() {
    remote = MockStaffRemoteDataSource();
  });

  blocTest<StaffBloc, StaffState>(
    'emits creating then success when a staff account is created',
    build: () {
      when(
        () => remote.createStaff(any()),
      ).thenAnswer((_) async => {'id': 'staff-1', 'fullName': 'Awa Traore'});
      return StaffBloc(remote);
    },
    act: (bloc) => bloc.add(
      const StaffCreationRequested({
        'fullName': 'Awa Traore',
        'email': 'awa@example.edu',
      }),
    ),
    expect: () => [
      isA<StaffCreating>(),
      isA<StaffCreationSuccess>().having(
        (state) => state.staff['id'],
        'staff id',
        'staff-1',
      ),
    ],
  );

  blocTest<StaffBloc, StaffState>(
    'emits a server failure when the API response is malformed',
    build: () {
      when(
        () => remote.createStaff(any()),
      ).thenThrow(const FormatException('invalid response'));
      return StaffBloc(remote);
    },
    act: (bloc) => bloc.add(
      const StaffCreationRequested({
        'fullName': 'Awa Traore',
        'email': 'awa@example.edu',
      }),
    ),
    expect: () => [
      isA<StaffCreating>(),
      isA<StaffCreationFailure>().having(
        (state) => state.failure,
        'failure',
        isA<ServerFailure>(),
      ),
    ],
  );
}
