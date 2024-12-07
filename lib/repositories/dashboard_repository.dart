import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;

class DashboardRepository {
  // Modify the queries to accept dynamic parameters
  static String getUserSalesDoneCountQuery(String agentId, String timeFrame, String accessToken) {
    return """
      query GetUserSalesDoneCount(\$agentId: [String!], \$timeFrame: String!, \$accessToken: String!) {
        getUserSalesDoneCount(
          agentId: \$agentId,
          timeFrame: \$timeFrame,
          accessToken: \$accessToken
        ) {
          count
          success
          error
        }
      }
    """;
  }

  static String getUserActiveChatCountQuery(String agentId, String timeFrame, String accessToken) {
    return """
      query GetUserActiveChatCount(\$agentId: [String!], \$timeFrame: String!, \$accessToken: String!){
        getUserActiveChatCount(
          agentId: \$agentId,
          timeFrame: \$timeFrame,
          accessToken: \$accessToken
        ) {
          count
          success
          error
        }
      }
    """;
  }

  static String getUserTotalChatCountQuery(String agentId, String timeFrame, String accessToken) {
    return """
      query GetUserTotalChatCount(\$agentId: [String!], \$timeFrame: String!, \$accessToken: String!){
        getUserTotalChatCount(
          agentId: \$agentId,
          timeFrame: \$timeFrame,
          accessToken: \$accessToken
        ) {
          count
          success
          error
        }
      }
    """;
  }

  static String getUserClosedChats(String agentId, String timeFrame, String accessToken) {
    return """
      query GetUserTotalChatCount(\$agentId: [String!], \$timeFrame: String!, \$accessToken: String!){
        getUserTotalChatCount(
          agentId: \$agentId,
          timeFrame: \$timeFrame,
          accessToken: \$accessToken
        ) {
          count
          success
          error
        }
      }
    """;
  }

  static String getDashboardUsersQuery(String panelType, int superAdminId, int cursor, int limit) {
    return """
      query GetDashboardUsers(\$paneltype: String!, \$mainSuperAdminId: Int!, \$cursor: Int!, \$limit: Int!){
        getDashboardUsers(
          paneltype: "\$panelType", 
          mainSuperAdminId: \$superAdminId, 
          cursor: \$cursor, 
          limit: \$limit
        ) {
          hasNextPage
          count
          success
          error
          data {
            loggedIn
            isOnline
            isConnected
            agentId
            username
            picture
            mainSuperAdminId
            managerId
          }
        }
      }
    """;
  }

  static String userPendingChatsDataQuery(int agentId, String accessToken) {
    return """
      query {
        userPendingChatsData(
          agentId: \$agentId, 
          accessToken: "\$accessToken"
        ) {
          success
          error
          result
        }
      }
    """;
  }

 /* static Future<Map<String, dynamic>?> executeGraphQLQuery({
    required String query,
    required Map<String, dynamic> variables,
    required String accessToken,
  }) async {
    const String graphQLEndpoint = "https://salesc.greenmarketing.us:8081/graphql"; // Replace with your endpoint

    try {
      final response = await http.post(
        Uri.parse(graphQLEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          "query": query,
          "variables": variables,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null) {
          print("GraphQL Errors: ${data['errors']}");
          Fluttertoast.showToast(
            msg:"Something went wrong 1",
            toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
            timeInSecForIosWeb: 1,             // For iOS/Web
            backgroundColor:  Color(0xffFF2C2C),
            textColor: Colors.white,
            fontSize: 16.0,
          );
          return null;
        }
        return data['data'];
      } else {
        if(response.statusCode==404){
          Fluttertoast.showToast(
            msg:"Unauthorized access, please login again.",
            toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
            timeInSecForIosWeb: 1,             // For iOS/Web
            backgroundColor:  Color(0xffFF2C2C),
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
       else{
          Fluttertoast.showToast(
            msg:"Something went wrong",
            toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
            timeInSecForIosWeb: 1,             // For iOS/Web
            backgroundColor:  Color(0xffFF2C2C),
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
        return null;
      }
    } catch (e) {
      print(e);
      Fluttertoast.showToast(
        msg:"Something went wrong 3",
        toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
        gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
        timeInSecForIosWeb: 1,             // For iOS/Web
        backgroundColor:  Color(0xffFF2C2C),
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return null;
    }
  }*/
}
