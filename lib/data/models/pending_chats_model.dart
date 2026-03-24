import 'dart:convert';
import '../../domain/entities/pending_chats.dart';

class PendingChatsModel extends PendingChats {
  const PendingChatsModel({
    required super.facebook,
    required super.whatsapp,
    required super.instagram,
    required super.success,
    super.error,
  });

  factory PendingChatsModel.fromJson(Map<String, dynamic> json) {
    return PendingChatsModel(
      facebook: json['facebook'] is int ? json['facebook'] : int.tryParse(json['facebook']?.toString() ?? '0') ?? 0,
      whatsapp: json['whatsapp'] is int ? json['whatsapp'] : int.tryParse(json['whatsapp']?.toString() ?? '0') ?? 0,
      instagram: json['instagram'] is int ? json['instagram'] : int.tryParse(json['instagram']?.toString() ?? '0') ?? 0,
      success: json['success'] == true || json['success'] == 1,
      error: json['error']?.toString(),
    );
  }

  factory PendingChatsModel.fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return PendingChatsModel.fromJson(json);
    } catch (e) {
      return const PendingChatsModel(
        facebook: 0,
        whatsapp: 0,
        instagram: 0,
        success: false,
        error: 'Failed to parse pending chats data',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'facebook': facebook,
      'whatsapp': whatsapp,
      'instagram': instagram,
      'success': success,
      'error': error,
    };
  }
}

