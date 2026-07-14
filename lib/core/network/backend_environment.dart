import 'package:equatable/equatable.dart';

class BackendEnvironment extends Equatable {
  const BackendEnvironment({
    this.host = 'localhost',
    this.identityPort = 3000,
    this.bookPort = 3001,
    this.transactionPort = 3002,
    this.scheme = 'http',
  });

  factory BackendEnvironment.fromDartDefine() {
    return const BackendEnvironment(
      host: String.fromEnvironment('API_HOST', defaultValue: 'localhost'),
      identityPort: int.fromEnvironment(
        'IDENTITY_PORT',
        defaultValue: 3000,
      ),
      bookPort: int.fromEnvironment('BOOK_PORT', defaultValue: 3001),
      transactionPort: int.fromEnvironment(
        'TRANSACTION_PORT',
        defaultValue: 3002,
      ),
      scheme: String.fromEnvironment('API_SCHEME', defaultValue: 'http'),
    );
  }

  final String host;
  final int identityPort;
  final int bookPort;
  final int transactionPort;
  final String scheme;

  Uri get identityBaseUri => Uri(scheme: scheme, host: host, port: identityPort);
  Uri get bookBaseUri => Uri(scheme: scheme, host: host, port: bookPort);
  Uri get transactionBaseUri =>
      Uri(scheme: scheme, host: host, port: transactionPort);

  @override
  List<Object> get props => [host, identityPort, bookPort, transactionPort, scheme];
}
