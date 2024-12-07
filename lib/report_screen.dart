import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/custom_app_bar.dart';
import 'package:kuikwit/repositories/report_repository.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Future<void> fetchChatTabularData({
    required int agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required int cursor,
    required int limit,
    required String type,
    required String source,
    required BuildContext context,
  }) async {
    final GraphQLClient client = GraphQLProvider.of(context).value;
    final QueryOptions options = QueryOptions(
      document: gql(ReportRepository.getChatTabularDataQuery),
      variables: {
        'agentId': agentId,
        'mainSuperAdminId': mainSuperAdminId,
        'start': start,
        'end': end,
        'cursor': cursor,
        'limit': limit,
        'type': type,
        'source': source,
      },
    );

    final result = await client.query(options);

    if (result.hasException) {
      print(result.exception.toString());
    } else {
      print(result.data);
    }
  }

  Future<void> fetchChatCountsGraphicalData({
    required int agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String type,
    required BuildContext context,
  }) async {
    final GraphQLClient client = GraphQLProvider.of(context).value;
    final QueryOptions options = QueryOptions(
      document: gql(ReportRepository.getChatCountsGraphicalQuery),
      variables: {
        'agentId': agentId,
        'mainSuperAdminId': mainSuperAdminId,
        'start': start,
        'end': end,
        'type': type,
      },
    );

    final result = await client.query(options);

    if (result.hasException) {
      print(result.exception.toString());
    } else {
      print(result.data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
          backgroundColor: const Color(0xFFfff5f6f5),
          body: SingleChildScrollView(

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomAppBar(
                  title: 'Reports',
                  onBackPressed: () {
                    Navigator.pop(context); // Go back to the previous screen
                  },
                ),
             Padding(
               padding: const EdgeInsets.all(16.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Container(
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
                       padding: const EdgeInsets.all(16.0),
                       child: Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Text(
                               "Customers Received",
                               style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400,color:Color(0xFF838383))
                           ),
                           SizedBox(height: 8),
                           Text(
                               "4208",
                               style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600,color:Color(0xFF272525))
                           ),
                         ],
                       ),
                     ),
                   ),

                   SizedBox(height: 16),

                   // Summary Section
                   SizedBox(
                     height:320,
                     child: Container(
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
                           children: [
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 Text(
                                     "Summary",
                                     style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400,color:Color(0xFF838383))
                                 ),
                                 ElevatedButton(
                                   onPressed: () {},
                                   style: ElevatedButton.styleFrom(
                                     backgroundColor:Color(0xff4D1277),
                                     shape: RoundedRectangleBorder(
                                       borderRadius: BorderRadius.circular(8),
                                     ),
                                   ),
                                   child: Text("Select date", style: TextStyle(
                                       color:Colors.white,
                                       fontSize: 12,
                                       fontWeight: FontWeight.w500),),
                                 ),
                               ],
                             ),
                             SizedBox(height: 16),
                             SizedBox(
                               height: 200,
                               child: LineChart(
                                 LineChartData(
                                   gridData: FlGridData(show: false),
                                   borderData: FlBorderData(show: false),
                                   titlesData: FlTitlesData(show: false),
                                   lineBarsData: [
                                     LineChartBarData(
                                       isCurved: true,
                                       color: Colors.blue,
                                       spots: [
                                         FlSpot(0, 0),
                                         FlSpot(1, 1.5),
                                         FlSpot(2, 1),
                                         FlSpot(3, 3),
                                         FlSpot(4, 2.5),
                                       ],
                                     ),
                                     LineChartBarData(
                                       isCurved: true,
                                       color: Colors.red,
                                       spots: [
                                         FlSpot(0, 0.5),
                                         FlSpot(1, 1),
                                         FlSpot(2, 2),
                                         FlSpot(3, 2.5),
                                         FlSpot(4, 3.5),
                                       ],
                                     ),
                                   ],
                                 ),
                               ),
                             ),
                           ],
                         ),
                       ),
                     ),
                   ),

                   SizedBox(height: 16),

                   // Pages Breakdown Section
                   SizedBox(
                     height:200,
                     child: Container(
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
                       child: const Padding(
                         padding: EdgeInsets.all(16.0),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               "Pages Breakdown",
                                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400,color:Color(0xFF838383))
                             ),
                             SizedBox(height: 16),
                             Row(
                               children: [
                                 SizedBox(width: 16),
                                 Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     LegendItem(
                                         color: Colors.blue,
                                         text: "Cable TV Satellite, Internet",number:"900"),
                                     LegendItem(
                                         color: Colors.red, text: "Internet & Cable",number:"400"),
                                     LegendItem(
                                         color: Colors.yellow,
                                         text: "Cable and Satellite",number:"700"),
                                   ],
                                 ),
                               ],
                             ),
                           ],
                         ),
                       ),
                     ),)
                 ],),
             )
              ],
            ),
          )),
    );
  }
}

class LegendItem extends StatelessWidget {
  final Color color;
  final String text;
  final String number;

  const LegendItem({required this.color, required this.text,required this.number});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.rectangle,
                ),
              ),
              SizedBox(width: 8),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xff272525),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          Text(
            number,
            style: const TextStyle(
              color: Color(0xff272525),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

