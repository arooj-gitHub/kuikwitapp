
import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/bottom_nav_bar.dart';
import 'package:kuikwit/custom_app_bar.dart';
import 'package:kuikwit/repositories/dashboard_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/users_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? activeAgentsCount;
  String? activeCustomersCount;
  String? totalChatsCount;
  String? closedChatsCount;

  final String agentId = "2";
  final String timeFrame = "today";
   String accessToken = "exampleAccessToken";

  @override
  void initState() {
    super.initState();

  }
  bool _hasFetchedData = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetchedData) {
      fetchMetrics();
      _hasFetchedData = true;
    }
  }

  void fetchMetrics() async {
    final GraphQLClient client = GraphQLProvider.of(context).value;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('accessToken');
    accessToken=token??"";
    // Fetch active agents count
    final QueryResult activeAgentsResult = await client.query(QueryOptions(
      document: gql(DashboardRepository.getUserActiveChatCountQuery("2", "today", token!)),
      variables: {
        'agentId': [agentId],
        'timeFrame': timeFrame,
        'accessToken': accessToken,
      },
    ));

    if (activeAgentsResult.hasException) {
      print("Error fetching active agents: ${activeAgentsResult.exception}");
    } else {
      setState(() {
        activeAgentsCount = activeAgentsResult.data?['getUserActiveChatCount']?['count'];
      });
    }

    // Fetch active customers count
    final QueryResult activeCustomersResult = await client.query(QueryOptions(
      document: gql(DashboardRepository.getDashboardUsersQuery("panelType", 1, 0, 10)),
      variables: {
        'panelType': "someType",
        'mainSuperAdminId': 1,
        'cursor': 0,
        'limit': 10,
      },
    ));

    if (activeCustomersResult.hasException) {
      print("Error fetching active customers: ${activeCustomersResult.exception}");
    } else {
      setState(() {
        activeCustomersCount = activeCustomersResult.data?['getDashboardUsers']?['count'];
      });
    }

    // Fetch total chats count
    final QueryResult totalChatsResult = await client.query(QueryOptions(
      document: gql(DashboardRepository.getUserTotalChatCountQuery(agentId, timeFrame, accessToken)),
      variables: {
        'agentId': [agentId],
        'timeFrame': timeFrame,
        'accessToken': accessToken,
      },
    ));

    if (totalChatsResult.hasException) {
      print("Error fetching total chats: ${totalChatsResult.exception}");
    } else {
      setState(() {
        totalChatsCount = totalChatsResult.data?['getUserTotalChatCount']?['count'];
      });
    }

    // Fetch closed chats count
    final QueryResult closedChatsResult = await client.query(QueryOptions(
      document: gql(DashboardRepository.getUserClosedChats(agentId, timeFrame, accessToken)),
      variables: {
        'agentId': [agentId],
        'timeFrame': timeFrame,
        'accessToken': accessToken,
      },
    ));

    if (closedChatsResult.hasException) {
      print("Error fetching closed chats: ${closedChatsResult.exception}");
    } else {
      setState(() {
        closedChatsCount = closedChatsResult.data?['getUserTotalChatCount']?['count'];
      });
    }
  }


  static Future<User?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();

    // Retrieve the user data as JSON string
    String? userJson = prefs.getString('userData');

    if (userJson != null) {
      User user = User.fromJson(jsonDecode(userJson));
      if (kDebugMode) {
        print('User data retrieved successfully: ${user.toJson()}');
      }
      return user;
    }
    return null; // Return null if no user data is found
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 2),
        backgroundColor: const Color(0xfff5f6f5),
        body:SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                title: 'Dashboard',
                onBackPressed: () {
                  Navigator.pop(context); // Go back to the previous screen
                },
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetricCard( activeAgentsCount != null ? activeAgentsCount.toString():"0", 'Active Agents'),
                    SizedBox(width:12),
                    _buildMetricCard( activeCustomersCount != null ? activeCustomersCount.toString() :"0", 'Active Customers'),

                  ],
                ),
                SizedBox(height:16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetricCard( totalChatsCount != null ? totalChatsCount.toString() :"0", 'Pending Chats'),
                    SizedBox(width:12),
                    _buildMetricCard(closedChatsCount != null ? closedChatsCount.toString():"0", 'Total Chats'),

                  ],
                ),
                const SizedBox(height: 16),
                _buildChartSection(context),
                const SizedBox(height: 16),
                _buildChatsByPagesSection(),
              ],),
            ),
            ],
          ),
        )
      ),
    );
  }


  Widget _buildMetricCard(String value, String title) {
    return Expanded(
      child: Container(
        width: 165,

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF777777).withOpacity(0.1),  // Shadow color
              offset: Offset(0, 1),      // Offset: x=0, y=1
              blurRadius: 10,            // Blur radius
              spreadRadius: 0,           // Spread radius
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13,vertical:20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600,color:Color(0xFF272525))),
              const SizedBox(height: 5),
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400,color:Color(0xFF838383))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF777777).withOpacity(0.1),  // Shadow color
            offset: Offset(0, 1),      // Offset: x=0, y=1
            blurRadius: 10,            // Blur radius
            spreadRadius: 0,           // Spread radius
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.only(left:16.0,right:12,top:8,bottom:8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Total Chats',
                  style: TextStyle(
                      color:Color(0xff838383),
                      fontSize: 14,
                      fontWeight: FontWeight.w400),
                ),
                SizedBox(width:8),
                Icon(Icons.bar_chart,   color:Color(0xff838383),size:18),
                Spacer(),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor:Color(0xff4D1277),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Select date',
                    style: TextStyle(
                        color:Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  maxY: 400,
                  barGroups: [
                    _buildBarGroup(0, 250, 400),
                    _buildBarGroup(1, 200, 400),
                    _buildBarGroup(2, 250, 400),
                    _buildBarGroup(3, 150, 400),
                  ],
                  titlesData: FlTitlesData(
                    topTitles:AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                        reservedSize: 35,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          );
                        },
                        interval: 100,
                      ),
                    ) ,
                    rightTitles:  AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                        reservedSize: 35,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          );
                        },
                        interval: 100,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 35,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          );
                        },
                        interval: 100,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['07 Nov', '08 Nov', '09 Nov', '10 Nov'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              days[value.toInt()],
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y2,
          color: Color(0xff4D1277).withOpacity(0.1),
          width: 20,
          borderRadius: BorderRadius.circular(0),
          rodStackItems: [
            BarChartRodStackItem(0, y1, Color(0xff4D1277)),
          ],
        ),
      ],
    );
  }

  void _showDatePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildDateOption('Today', context),
              _buildDateOption('Yesterday', context),
              _buildDateOption('This Week', context),
              _buildDateOption('This Month', context),
              _buildDateOption('Custom', context, isCustom: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateOption(String title, BuildContext context, {bool isCustom = false}) {
    return ListTile(
      title: Text(title),
      onTap: () {
        if (isCustom) {
          // Open custom date picker
          Navigator.pop(context);
         // _showCustomDatePicker(context);
        } else {
          Navigator.pop(context);
        }
      },
    );
  }
  Widget _buildChatsByPagesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF777777).withOpacity(0.1),  // Shadow color
            offset: Offset(0, 1),      // Offset: x=0, y=1
            blurRadius: 10,            // Blur radius
            spreadRadius: 0,           // Spread radius
          ),
        ],
      ),
      child: ListTile(
        title: const Text('Chats By Pages', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400,color:Color(0xFF838383)) ),
        trailing: IconButton(icon: Icon(Icons.more_horiz), onPressed: () {}),
        onTap: () {},
      ),
    );
  }



  /// call dashboard top tiles api
  Future<Map<String, dynamic>?> fetchUserSalesDoneCount(
      String agentId, String timeFrame, String accessToken) async {
    final query = DashboardRepository.getUserSalesDoneCountQuery(agentId, timeFrame, accessToken);
    final variables = {
      "agentId": [agentId],
      "timeFrame": timeFrame,
      "accessToken": accessToken,
    };
/*    return await DashboardRepository.executeGraphQLQuery(
      query: query,
      variables: variables,
      accessToken: accessToken,
    );*/
  }

  Future<Map<String, dynamic>?> fetchUserActiveChatCount(
      String agentId, String timeFrame, String accessToken) async {
    final query = DashboardRepository.getUserActiveChatCountQuery(agentId, timeFrame, accessToken);
    final variables = {
      "agentId": [agentId],
      "timeFrame": timeFrame,
      "accessToken": accessToken,
    };
   /* return await DashboardRepository.executeGraphQLQuery(
      query: query,
      variables: variables,
      accessToken: accessToken,
    );*/
  }

  Future<Map<String, dynamic>?> fetchUserTotalChatCount(
      String agentId, String timeFrame, String accessToken) async {
    final query = DashboardRepository.getUserTotalChatCountQuery(agentId, timeFrame, accessToken);
    final variables = {
      "agentId": [agentId],
      "timeFrame": timeFrame,
      "accessToken": accessToken,
    };
  /*  return await DashboardRepository.executeGraphQLQuery(
      query: query,
      variables: variables,
      accessToken: accessToken,
    );*/
  }

  Future<Map<String, dynamic>?> fetchUserClosedChats(
      String agentId, String timeFrame, String accessToken) async {
    final query = DashboardRepository.getUserClosedChats(agentId, timeFrame, accessToken);
    final variables = {
      "agentId": [agentId],
      "timeFrame": timeFrame,
      "accessToken": accessToken,
    };
   /* return await DashboardRepository.executeGraphQLQuery(
      query: query,
      variables: variables,
      accessToken: accessToken,
    );*/
  }

}
