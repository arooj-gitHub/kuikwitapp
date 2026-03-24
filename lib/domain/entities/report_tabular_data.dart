import 'package:equatable/equatable.dart';

class ReportTabularData extends Equatable {
  final String id;
  final String date; // Unix timestamp as string
  final String customerName;
  final String source;
  final String? labels;
  final String pageName;
  final String agentName;
  final String agentId;

  const ReportTabularData({
    required this.id,
    required this.date,
    required this.customerName,
    required this.source,
    this.labels,
    required this.pageName,
    required this.agentName,
    required this.agentId,
  });

  @override
  List<Object?> get props => [
        id,
        date,
        customerName,
        source,
        labels,
        pageName,
        agentName,
        agentId,
      ];
}

class ReportTabularDataList extends Equatable {
  final List<ReportTabularData> chatData;
  final int dataCounts;
  final bool hasNextPage;
  final bool success;
  final String? error;

  const ReportTabularDataList({
    required this.chatData,
    required this.dataCounts,
    required this.hasNextPage,
    required this.success,
    this.error,
  });

  @override
  List<Object?> get props => [chatData, dataCounts, hasNextPage, success, error];
}
