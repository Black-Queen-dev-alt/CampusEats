import 'package:campus_eats_mobile/core/errors/failure.dart';

sealed class StaffState {
  const StaffState();
}

class StaffInitial extends StaffState {
  const StaffInitial();
}

class StaffCreating extends StaffState {
  const StaffCreating();
}

class StaffCreationSuccess extends StaffState {
  const StaffCreationSuccess(this.staff);

  final Map<String, dynamic> staff;
}

class StaffCreationFailure extends StaffState {
  const StaffCreationFailure(this.failure);

  final Failure failure;
}
