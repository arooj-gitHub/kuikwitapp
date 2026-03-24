import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../models/twilio_configuration_model.dart';

abstract class TwilioRemoteDataSource {
  Future<TwilioConfigurationModel> getTwilioConfiguration();
  Future<bool> addTwilioConfiguration(String accountSID, String authToken);
  Future<bool> disconnectTwilioConfiguration(String accountSID, String authToken);
  Future<bool> addTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
  Future<bool> connectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
  Future<bool> disconnectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
}

class TwilioRemoteDataSourceImpl implements TwilioRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  TwilioRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  @override
  Future<TwilioConfigurationModel> getTwilioConfiguration() async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getTwilioConfigurationQuery = """
        query getTwilioConfiguration {
          getTwilioConfiguration {
            authToken
            accountSID
            phoneNumber {
              phoneNumber
              active
              __typename
            }
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getTwilioConfigurationQuery),
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get Twilio configuration',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getTwilioConfiguration'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return TwilioConfigurationModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get Twilio configuration: ${e.toString()}');
    }
  }

  @override
  Future<bool> addTwilioConfiguration(String accountSID, String authToken) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      // Get mainSuperAdminId from user data
      final userData = await HelperFunctions.getUserData();
      if (userData == null) {
        throw const ServerFailure('User not logged in');
      }

      final mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
      if (mainSuperAdminId == null || mainSuperAdminId.isEmpty) {
        throw const ServerFailure('Invalid user data');
      }

      final mainSuperAdminIdInt = int.tryParse(mainSuperAdminId);
      if (mainSuperAdminIdInt == null) {
        throw const ServerFailure('Invalid mainSuperAdminId format');
      }

      const String addTwilioConfigurationMutation = """
        mutation addTwilioConfiguration(\$accountSID: String!, \$authToken: String!, \$mainSuperAdminId: ID!) {
          addTwilioConfiguration(
            accountSID: \$accountSID
            authToken: \$authToken
            mainSuperAdminId: \$mainSuperAdminId
          ) {
            result
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(addTwilioConfigurationMutation),
        variables: {
          'accountSID': accountSID,
          'authToken': authToken,
          'mainSuperAdminId': mainSuperAdminIdInt,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to add Twilio configuration',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addTwilioConfiguration'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to add Twilio configuration');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add Twilio configuration: ${e.toString()}');
    }
  }

  @override
  Future<bool> disconnectTwilioConfiguration(String accountSID, String authToken) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String disconnectTwilioConfigurationMutation = """
        mutation disconnectTwilioConfiguration(\$accountSID: String!, \$authToken: String!) {
          disconnectTwilioConfiguration(accountSID: \$accountSID, authToken: \$authToken) {
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(disconnectTwilioConfigurationMutation),
        variables: {
          'accountSID': accountSID,
          'authToken': authToken,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to disconnect Twilio configuration',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['disconnectTwilioConfiguration'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to disconnect Twilio configuration');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to disconnect Twilio configuration: ${e.toString()}');
    }
  }

  @override
  Future<bool> addTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String addTwilioPhoneNumberMutation = """
        mutation addTwilioPhoneNumber(\$accountSID: String!, \$authToken: String!, \$phoneNumber: String!) {
          addTwilioPhoneNumber(accountSID: \$accountSID, authToken: \$authToken, phoneNumber: \$phoneNumber) {
            success
            error
            result
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(addTwilioPhoneNumberMutation),
        variables: {
          'accountSID': accountSID,
          'authToken': authToken,
          'phoneNumber': phoneNumber,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to add Twilio phone number',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addTwilioPhoneNumber'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to add Twilio phone number');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add Twilio phone number: ${e.toString()}');
    }
  }

  @override
  Future<bool> connectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String connectTwilioPhoneNumberMutation = """
        mutation connectTwilioPhoneNumber(\$accountSID: String!, \$authToken: String!, \$phoneNumber: String!) {
          connectTwilioPhoneNumber(accountSID: \$accountSID, authToken: \$authToken, phoneNumber: \$phoneNumber) {
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(connectTwilioPhoneNumberMutation),
        variables: {
          'accountSID': accountSID,
          'authToken': authToken,
          'phoneNumber': phoneNumber,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to connect Twilio phone number',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['connectTwilioPhoneNumber'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to connect Twilio phone number');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to connect Twilio phone number: ${e.toString()}');
    }
  }

  @override
  Future<bool> disconnectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String disconnectTwilioPhoneNumberMutation = """
        mutation disconnectTwilioPhoneNumber(\$accountSID: String!, \$authToken: String!, \$phoneNumber: String!) {
          disconnectTwilioPhoneNumber(accountSID: \$accountSID, authToken: \$authToken, phoneNumber: \$phoneNumber) {
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(disconnectTwilioPhoneNumberMutation),
        variables: {
          'accountSID': accountSID,
          'authToken': authToken,
          'phoneNumber': phoneNumber,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to disconnect Twilio phone number',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['disconnectTwilioPhoneNumber'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to disconnect Twilio phone number');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to disconnect Twilio phone number: ${e.toString()}');
    }
  }
}
