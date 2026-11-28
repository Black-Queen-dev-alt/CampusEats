import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class AdminCatalogEvent extends Equatable {
  const AdminCatalogEvent();

  @override
  List<Object?> get props => const [];
}

class AdminCatalogRequested extends AdminCatalogEvent {
  const AdminCatalogRequested(this.date);
  final String date;

  @override
  List<Object?> get props => [date];
}

class DishCreated extends AdminCatalogEvent {
  const DishCreated(this.data, {this.image});
  final Map<String, dynamic> data;
  final XFile? image;

  @override
  List<Object?> get props => [data, image];
}

class DishUpdated extends AdminCatalogEvent {
  const DishUpdated(this.id, this.data, {this.image});
  final String id;
  final Map<String, dynamic> data;
  final XFile? image;

  @override
  List<Object?> get props => [id, data, image];
}

class MenuSaved extends AdminCatalogEvent {
  const MenuSaved(this.data, {this.id});
  final String? id;
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [id, data];
}

class SlotCreated extends AdminCatalogEvent {
  const SlotCreated(this.data);
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [data];
}

class SlotUpdated extends AdminCatalogEvent {
  const SlotUpdated(this.id, this.data);
  final String id;
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [id, data];
}
