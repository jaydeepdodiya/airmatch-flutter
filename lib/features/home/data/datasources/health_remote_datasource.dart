import '../../../../core/network/dio_client.dart';

abstract class HealthRemoteDataSource {
  Future<Map<String, dynamic>> checkHealth();
}

class HealthRemoteDataSourceImpl implements HealthRemoteDataSource {
  HealthRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<Map<String, dynamic>> checkHealth() => _client.get('/api/health');
}
