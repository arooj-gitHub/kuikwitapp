import 'package:graphql_flutter/graphql_flutter.dart';

class ReportRepository{


  static const String getChatTabularDataQuery = r'''
  query getReportChatTabularData($agentId: Int, $mainSuperAdminId: Int, $start: String, $end: String, $cursor: Int, $limit: Int, $type: String, $source: String) {
    getReportChatTabularData(
      agentId: $agentId,
      mainSuperAdminId: $mainSuperAdminId,
      start: $start,
      end: $end,
      cursor: $cursor,
      limit: $limit,
      type: $type,
      source: $source
    ) {
      success
      error
      data {
        dataCounts
        hasNextPage
        chatdata {
          id
          date
          customerName
          source
          labels
          pageName
          agentName
          agentId
        }
      }
    }
  }
''';

  static const String getChatCountsGraphicalQuery = r'''
  query getReportChatCountsPerPageGraphicalData($agentId: Int, $mainSuperAdminId: Int, $start: String, $end: String, $type: String) {
    getReportChatCountsPerPageGraphicalData(
      agentId: $agentId,
      mainSuperAdminId: $mainSuperAdminId,
      start: $start,
      end: $end,
      type: $type
    ) {
      success
      error
      data {
        date
        source
        pageName
        count
        agentId
        pageId
      }
    }
  }
''';



}