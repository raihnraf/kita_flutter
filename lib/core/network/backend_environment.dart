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
    const hostVal = String.fromEnvironment('API_HOST', defaultValue: 'localhost');
    const identityPortVal = int.fromEnvironment('IDENTITY_PORT', defaultValue: 3000);
    const bookPortVal = int.fromEnvironment('BOOK_PORT', defaultValue: 3001);
    const transactionPortVal = int.fromEnvironment('TRANSACTION_PORT', defaultValue: 3002);
    const schemeVal = String.fromEnvironment('API_SCHEME', defaultValue: 'http');

    return const BackendEnvironment(
      host: hostVal,
      identityPort: identityPortVal,
      bookPort: bookPortVal,
      transactionPort: transactionPortVal,
      scheme: schemeVal,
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
