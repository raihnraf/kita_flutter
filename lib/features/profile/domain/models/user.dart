import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.fullName,
    required this.email,
    required this.activeLoansCount,
  });

  final String fullName;
  final String email;
  final int activeLoansCount;

  @override
  List<Object?> get props => [fullName, email, activeLoansCount];
}
