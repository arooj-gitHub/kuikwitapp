import '../../domain/entities/chat_count.dart';

class ChatCountModel extends ChatCount {
  const ChatCountModel({
    required super.count,
    required super.success,
    super.error,
  });

  factory ChatCountModel.fromJson(Map<String, dynamic> json) {
    return ChatCountModel(
      count: json['count'] is int ? json['count'] : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
      success: json['success'] == true || json['success'] == 1,
      error: json['error']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'success': success,
      'error': error,
    };
  }
}
