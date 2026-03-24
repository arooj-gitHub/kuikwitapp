import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../models/report_tabular_data_model.dart';
import '../models/report_graphical_data_model.dart';

abstract class ReportRemoteDataSource {
  Future<ReportTabularDataListModel> getReportChatTabularData({
    required String agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String source,
    String? type,
    int? cursor,
    required int limit,
  });

  Future<List<ReportGraphicalDataModel>> getReportChatCountsPerPageGraphicalData({
    required String agentId,
    required int mainSuperAdminId,
    String? start,
    String? end,
    String? type,
  });
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  ReportRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  @override
  Future<ReportTabularDataListModel> getReportChatTabularData({
    required String agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String source,
    String? type,
    int? cursor,
    required int limit,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getReportChatTabularDataQuery = """
        query getReportChatTabularData(\$agentId: ID!, \$mainSuperAdminId: ID!, \$start: String!, \$end: String!, \$source: String!, \$cursor: Int, \$limit: Int!, \$type: String) {
          getReportChatTabularData(
            agentId: \$agentId
            mainSuperAdminId: \$mainSuperAdminId
            start: \$start
            end: \$end
            cursor: \$cursor
            limit: \$limit
            source: \$source
            type: \$type
          ) {
            success
            error
            data {
              dataCounts
              chatdata {
                id
                date
                customerName
                source
                labels
                pageName
                agentName
                agentId
                __typename
              }
              hasNextPage
              __typename
            }
            __typename
          }
        }
      """;

      final Map<String, dynamic> variables = {
        'agentId': agentId,
        'mainSuperAdminId': mainSuperAdminId,
        'start': start,
        'end': end,
        'source': source,
        'limit': limit,
      };
      if (cursor != null) variables['cursor'] = cursor;
      if (type != null) variables['type'] = type;

      final QueryOptions options = QueryOptions(
        document: gql(getReportChatTabularDataQuery),
        variables: variables,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get report chat tabular data',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getReportChatTabularData'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ReportTabularDataListModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get report chat tabular data: ${e.toString()}');
    }
  }

  @override
  Future<List<ReportGraphicalDataModel>> getReportChatCountsPerPageGraphicalData({
    required String agentId,
    required int mainSuperAdminId,
    String? start,
    String? end,
    String? type,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getReportChatCountsPerPageGraphicalDataQuery = """
        query getReportChatCountsPerPageGraphicalData(\$agentId: ID!, \$mainSuperAdminId: ID!, \$start: String, \$end: String, \$type: String) {
          getReportChatCountsPerPageGraphicalData(
            agentId: \$agentId
            mainSuperAdminId: \$mainSuperAdminId
            start: \$start
            end: \$end
            type: \$type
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
              __typename
            }
            __typename
          }
        }
      """;

      final Map<String, dynamic> variables = {
        'agentId': agentId,
        'mainSuperAdminId': mainSuperAdminId,
      };
      if (start != null) variables['start'] = start;
      if (end != null) variables['end'] = end;
      if (type != null) variables['type'] = type;

      final QueryOptions options = QueryOptions(
        document: gql(getReportChatCountsPerPageGraphicalDataQuery),
        variables: variables,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get report chat counts per page graphical data',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getReportChatCountsPerPageGraphicalData'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] != true && responseData['success'] != 1) {
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to get report chat counts per page graphical data');
      }

      final data = responseData['data'];
      if (data == null || data is! List) {
        return [];
      }

      return (data)
          .map((item) => ReportGraphicalDataModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get report chat counts per page graphical data: ${e.toString()}');
    }
  }
}
