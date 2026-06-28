import '../../../../core/error/result.dart';
import '../entities/trip_page.dart';
import '../repositories/trip_repository.dart';

class GetTrips {
  const GetTrips(this._repository);

  final TripRepository _repository;

  Future<Result<TripPage>> call({int page = 1, int limit = 20}) =>
      _repository.getTrips(page: page, limit: limit);
}
