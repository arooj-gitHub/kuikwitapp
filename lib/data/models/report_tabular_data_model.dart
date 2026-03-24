import '../../domain/entities/report_tabular_data.dart';

class ReportTabularDataModel extends ReportTabularData {
  const ReportTabularDataModel({
    required super.id,
    required super.date,
    required super.customerName,
    required super.source,
    super.labels,
    required super.pageName,
    required super.agentName,
    required super.agentId,
  });

  factory ReportTabularDataModel.fromJson(Map<String, dynamic> json) {
    return ReportTabularDataModel(
      id: json['id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      labels: json['labels']?.toString(),
      pageName: json['pageName']?.toString() ?? '',
      agentName: json['agentName']?.toString() ?? '',
      agentId: json['agentId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'customerName': customerName,
      'source': source,
      'labels': labels,
      'pageName': pageName,
      'agentName': agentName,
      'agentId': agentId,
    };
  }
}

class ReportTabularDataListModel extends ReportTabularDataList {
  const ReportTabularDataListModel({
    required super.chatData,
    required super.dataCounts,
    required super.hasNextPage,
    required super.success,
    super.error,
  });

  factory ReportTabularDataListModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    List<ReportTabularDataModel> chatDataList = [];
    
    if (data != null && data['chatdata'] != null && data['chatdata'] is List) {
      chatDataList = (data['chatdata'] as List)
          .map((item) => ReportTabularDataModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return ReportTabularDataListModel(
      chatData: chatDataList,
      dataCounts: data?['dataCounts'] is int 
          ? data['dataCounts'] 
          : int.tryParse(data?['dataCounts']?.toString() ?? '0') ?? 0,
      hasNextPage: data?['hasNextPage'] == true || data?['hasNextPage'] == 1,
      success: json['success'] == true || json['success'] == 1,
      error: json['error']?.toString(),
    );
  }
}
