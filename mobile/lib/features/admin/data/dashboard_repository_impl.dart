import '../domain/dashboard.dart';
import '../domain/dashboard_repository.dart';
import 'admin_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this.remoteDataSource);

  final AdminRemoteDataSource remoteDataSource;

  @override
  Future<Dashboard> getDashboard() {
    return remoteDataSource.getDashboard();
  }
}
