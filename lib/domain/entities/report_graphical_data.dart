import 'package:equatable/equatable.dart';

class ReportGraphicalData extends Equatable {
  final String date;
  final String source;
  final String pageName;
  final int count;
  final String agentId;
  final String pageId;

  const ReportGraphicalData({
    required this.date,
    required this.source,
    required this.pageName,
    required this.count,
    required this.agentId,
    required this.pageId,
  });

  @override
  List<Object?> get props => [date, source, pageName, count, agentId, pageId];
}
