sealed class StaffEvent {
  const StaffEvent();
}

class StaffCreationRequested extends StaffEvent {
  const StaffCreationRequested(this.data);

  final Map<String, dynamic> data;
}
