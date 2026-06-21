part of 'home_bloc.dart';

enum ApiStatus { initial, loading, connected, error }

class HomeState extends Equatable {
  const HomeState({
    this.apiStatus = ApiStatus.initial,
    this.apiService,
    this.errorMessage,
  });

  final ApiStatus apiStatus;
  final String? apiService;
  final String? errorMessage;

  HomeState copyWith({
    ApiStatus? apiStatus,
    String? apiService,
    String? errorMessage,
  }) {
    return HomeState(
      apiStatus: apiStatus ?? this.apiStatus,
      apiService: apiService ?? this.apiService,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [apiStatus, apiService, errorMessage];
}
