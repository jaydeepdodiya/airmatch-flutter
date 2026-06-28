import 'package:equatable/equatable.dart';

class SelectedDestination extends Equatable {
  const SelectedDestination({
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;

  @override
  List<Object?> get props => [label, lat, lng];
}
