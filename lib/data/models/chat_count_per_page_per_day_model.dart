import 'dart:convert';
import '../../domain/entities/chat_count_per_page_per_day.dart';

class ChatCountPerPagePerDayModel extends ChatCountPerPagePerDay {
  const ChatCountPerPagePerDayModel({
    required super.date,
    required super.pageId,
    required super.source,
    required super.pageName,
    required super.count,
  });

  factory ChatCountPerPagePerDayModel.fromJson(Map<String, dynamic> json) {
    return ChatCountPerPagePerDayModel(
      date: json['date']?.toString() ?? '',
      pageId: json['pageId']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      pageName: json['pageName']?.toString() ?? '',
      count: json['count'] is int ? json['count'] : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
    );
  }

  static List<ChatCountPerPagePerDayModel> fromJsonString(String jsonString) {
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => ChatCountPerPagePerDayModel.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'pageId': pageId,
      'source': source,
      'pageName': pageName,
      'count': count,
    };
  }
}
