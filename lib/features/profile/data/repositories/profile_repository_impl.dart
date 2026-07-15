import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
    required TransactionRepository transactionRepository,
  })  : _remoteDataSource = remoteDataSource,
        _transactionRepository = transactionRepository;

  final ProfileRemoteDataSource _remoteDataSource;
  final TransactionRepository _transactionRepository;

  @override
  Future<User> getProfile() async {
    final dto = await _remoteDataSource.getProfile();
    
    int activeLoansCount = 0;
    try {
      final activeLoans = await _transactionRepository.getActiveLoans();
      activeLoansCount = activeLoans.length;
    } catch (e) {
      activeLoansCount = dto.activeLoansCount;
    }

    return User(
      fullName: dto.fullName,
      email: dto.email,
      activeLoansCount: activeLoansCount,
    );
  }
}

