import '../../domain/entities/report_graphical_data.dart';

class ReportGraphicalDataModel extends ReportGraphicalData {
  const ReportGraphicalDataModel({
    required super.date,
    required super.source,
    required super.pageName,
    required super.count,
    required super.agentId,
    required super.pageId,
  });

  factory ReportGraphicalDataModel.fromJson(Map<String, dynamic> json) {
    return ReportGraphicalDataModel(
      date: json['date']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      pageName: json['pageName']?.toString() ?? '',
      count: json['count'] is int ? json['count'] : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
      agentId: json['agentId']?.toString() ?? '',
      pageId: json['pageId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'source': source,
      'pageName': pageName,
      'count': count,
      'agentId': agentId,
      'pageId': pageId,
    };
  }
}
