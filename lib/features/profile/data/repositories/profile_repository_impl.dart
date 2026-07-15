import 'package:flutter/foundation.dart';
import '../../../transactions/data/datasources/transaction_remote_data_source.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
    required TransactionRemoteDataSource transactionRemoteDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _transactionRemoteDataSource = transactionRemoteDataSource;

  final ProfileRemoteDataSource _remoteDataSource;
  final TransactionRemoteDataSource _transactionRemoteDataSource;

  @override
  Future<User> getProfile() async {
    final dto = await _remoteDataSource.getProfile();

    int activeLoansCount = 0;
    try {
      final activeLoans = await _transactionRemoteDataSource.getActiveLoans();
      activeLoansCount = activeLoans.length;
    } catch (e, s) {
      // Log the error so we can see why it fails in the console
      debugPrint('❌ ProfileRepositoryImpl error fetching active loans: $e');
      debugPrint(s.toString());
      activeLoansCount = 0;
    }

    return User(
      fullName: dto.fullName,
      email: dto.email,
      activeLoansCount: activeLoansCount,
    );
  }
}
