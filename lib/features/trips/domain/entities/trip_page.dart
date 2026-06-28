import 'package:equatable/equatable.dart';

import 'trip.dart';

class TripPage extends Equatable {
  const TripPage({
    required this.trips,
    required this.page,
    required this.total,
    required this.hasMore,
  });

  final List<Trip> trips;
  final int page;
  final int total;
  final bool hasMore;

  @override
  List<Object?> get props => [trips, page, total, hasMore];
}
