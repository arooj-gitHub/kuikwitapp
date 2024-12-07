import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/edit_canned_response.dart';
import 'package:kuikwit/repositories/settings_repository.dart';

import 'add_canned_response.dart';

class GetCannedResponses extends StatefulWidget {
  const GetCannedResponses({super.key});

  @override
  State<GetCannedResponses> createState() => _GetCannedResponsesState();
}

class _GetCannedResponsesState extends State<GetCannedResponses> {

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Query(
          options: QueryOptions(
            document: gql(SettingRepository.fetchCannedResponsesQuery),
          ),
          builder: (QueryResult result, {refetch, fetchMore}) {
            if (result.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (result.hasException) {
              return Center(child: Text("Error: ${result.exception.toString()}"));
            }

            final responses = result.data?['getUserCannedResponses'] ?? [];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            child: const Icon(
                              Icons.arrow_back,
                              color: Color(0xff272525),
                              size: 20,
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Canned Response",
                            style: TextStyle(
                              color: Color(0xff272525),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const CreateCannedResponseScreen()),
                          );
                        },
                        child: const Text(
                          "+ Add new",
                          style: TextStyle(
                            color: Color(0xff4D1277),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F6F7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    "${responses.length} canned responses",
                    style: const TextStyle(
                      color: Color(0xff777777),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: responses.length,
                    itemBuilder: (context, index) {
                      final response = responses[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => EditCannedResponse(
                                      responseController: response['long'],
                                      shortcutController: response['short'],
                                    )),
                              );
                            },
                            child: Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                response['long'] ?? "",
                                style: const TextStyle(
                                  color: Color(0xff272525),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            margin: const EdgeInsets.only(left: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xffF3F4F6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Text(
                              response['short'] ?? "",
                              style: const TextStyle(
                                color: Color(0xff777777),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Divider(
                            color: Color(0xffDFE2E5),
                            thickness: 0.5,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
