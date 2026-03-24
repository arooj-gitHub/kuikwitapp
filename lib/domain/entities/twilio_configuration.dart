import 'package:equatable/equatable.dart';
import 'twilio_phone_number.dart';

class TwilioConfiguration extends Equatable {
  final String? authToken;
  final String? accountSID;
  final List<TwilioPhoneNumber> phoneNumbers;

  const TwilioConfiguration({
    this.authToken,
    this.accountSID,
    this.phoneNumbers = const [],
  });

  bool get isConfigured => authToken != null && accountSID != null;
  bool get hasPhoneNumbers => phoneNumbers.isNotEmpty;

  @override
  List<Object?> get props => [authToken, accountSID, phoneNumbers];
}
