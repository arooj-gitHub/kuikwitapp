import '../../domain/entities/twilio_configuration.dart';
import 'twilio_phone_number_model.dart';

class TwilioConfigurationModel extends TwilioConfiguration {
  const TwilioConfigurationModel({
    super.authToken,
    super.accountSID,
    super.phoneNumbers = const [],
  });

  factory TwilioConfigurationModel.fromJson(Map<String, dynamic> json) {
    List<TwilioPhoneNumberModel> phoneNumbersList = [];
    
    // Handle phoneNumber as array or single object
    if (json['phoneNumber'] != null) {
      if (json['phoneNumber'] is List) {
        // It's an array
        final phoneNumbersArray = json['phoneNumber'] as List;
        phoneNumbersList = phoneNumbersArray
            .map((item) => TwilioPhoneNumberModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (json['phoneNumber'] is Map) {
        // It's a single object (legacy format)
        phoneNumbersList = [
          TwilioPhoneNumberModel.fromJson(json['phoneNumber'] as Map<String, dynamic>)
        ];
      }
    }

    return TwilioConfigurationModel(
      authToken: json['authToken']?.toString(),
      accountSID: json['accountSID']?.toString(),
      phoneNumbers: phoneNumbersList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authToken': authToken,
      'accountSID': accountSID,
      'phoneNumber': phoneNumbers.map((pn) => (pn as TwilioPhoneNumberModel).toJson()).toList(),
    };
  }
}
