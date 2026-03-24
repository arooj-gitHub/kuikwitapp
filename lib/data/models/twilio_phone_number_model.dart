import '../../domain/entities/twilio_phone_number.dart';

class TwilioPhoneNumberModel extends TwilioPhoneNumber {
  const TwilioPhoneNumberModel({
    required super.phoneNumber,
    required super.active,
  });

  factory TwilioPhoneNumberModel.fromJson(Map<String, dynamic> json) {
    return TwilioPhoneNumberModel(
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      active: json['active'] == true || json['active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'active': active,
    };
  }
}
