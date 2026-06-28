import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/core/error/failures.dart';
import 'package:airmatch/core/error/result.dart';
import 'package:airmatch/core/network/api_error_mapper.dart';
import 'package:airmatch/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:airmatch/features/profile/data/models/user_profile_model.dart';
import 'package:airmatch/features/profile/data/repositories/profile_repository_impl.dart';

class _MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource {}

void main() {
  late _MockProfileRemoteDataSource remote;
  late ProfileRepositoryImpl repository;

  const sampleProfile = UserProfileModel(
    uid: 'uid-1',
    displayName: 'Jay',
    email: 'jay@airmatch.dev',
    languages: ['English'],
    onboardingCompleted: true,
  );

  setUpAll(() {
    registerFallbackValue(sampleProfile);
  });

  setUp(() {
    remote = _MockProfileRemoteDataSource();
    repository = ProfileRepositoryImpl(remote);
  });

  group('ProfileRepositoryImpl', () {
    test('getProfile returns Success', () async {
      when(() => remote.fetchProfile()).thenAnswer((_) async => sampleProfile);

      final result = await repository.getProfile();

      expect(result, isA<Success>());
      expect((result as Success).value, sampleProfile);
    });

    test('getProfile returns NotFoundFailure on 404', () async {
      when(() => remote.fetchProfile()).thenThrow(
        const ApiException('User profile not found', statusCode: 404),
      );

      final result = await repository.getProfile();

      expect(result, isA<Failed>());
      expect((result as Failed).failure, isA<NotFoundFailure>());
    });

    test('updateProfile returns Success', () async {
      when(() => remote.saveProfile(any())).thenAnswer((_) async {
        return sampleProfile;
      });

      final result = await repository.updateProfile(sampleProfile);

      expect(result, isA<Success>());
    });
  });
}
