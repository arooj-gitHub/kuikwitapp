import 'package:equatable/equatable.dart';

class TwilioPhoneNumber extends Equatable {
  final String phoneNumber;
  final bool active;

  const TwilioPhoneNumber({
    required this.phoneNumber,
    required this.active,
  });

  @override
  List<Object?> get props => [phoneNumber, active];
}
