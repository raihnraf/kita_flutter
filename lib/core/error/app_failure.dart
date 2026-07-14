sealed class AppFailure {
  const AppFailure(this.message);

  final String message;
}

final class ServerFailure extends AppFailure {
  const ServerFailure(super.message);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message);
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}
