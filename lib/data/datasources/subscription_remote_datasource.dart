import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../models/package_model.dart';
import '../models/current_subscription_model.dart';

abstract class SubscriptionRemoteDataSource {
  Future<List<PackageModel>> getPackagesDetails();
  Future<CurrentSubscriptionDataModel> getCurrentSubscriptions({
    required String subscriptionId,
    required String stripeCustomerId,
  });
  Future<bool> addPaymentMethodForCustomer({
    required String stripeCustomerId,
    required String paymentMethodId,
  });
  Future<bool> removePaymentMethodForCustomer({
    required String paymentMethodId,
  });
}

class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  SubscriptionRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String getPackagesDetailsQuery = """
    query GetPackagesDetails {
      getPackagesDetails {
        success
        error
        data {
          name
          prices {
            interval
            price
            priceId
            intervalCount
            currency
            __typename
          }
          productId
          features
          __typename
        }
        __typename
      }
    }
  """;

  static const String getCurrentSubscriptionsQuery = r'''
    query getCurrentSubscriptions($subscriptionId: String!, $stripeCustomerId: String!) {
      getCurrentSubscriptions(
        subscriptionId: $subscriptionId
        stripeCustomerId: $stripeCustomerId
      ) {
        success
        error
        result {
          packageName
          price
          interval
          intervalCount
          renewalDate
          currentUsersCount
          maxUsersCount
          paymentMethods {
            id
            brand
            last4
            expiry
            isDefault
            __typename
          }
          invoices {
            id
            amount
            currency
            date
            status
            invoiceUrl
            __typename
          }
          __typename
        }
        __typename
      }
    }
  ''';

  static const String addPaymentMethodMutation = r'''
    mutation addPaymentMethodForCustomer($stripeCustomerId: String!, $paymentMethodId: String!) {
      addPaymentMethodForCustomer(
        stripeCustomerId: $stripeCustomerId
        paymentMethodId: $paymentMethodId
      ) {
        success
        message
        paymentMethod {
          id
          brand
          last4
          expiry
          isDefault
          __typename
        }
        __typename
      }
    }
  ''';

  static const String removePaymentMethodMutation = r'''
    mutation removePaymentMethodForCustomer($paymentMethodId: String!) {
      removePaymentMethodForCustomer(paymentMethodId: $paymentMethodId) {
        success
        message
        __typename
      }
    }
  ''';

  @override
  Future<List<PackageModel>> getPackagesDetails() async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(getPackagesDetailsQuery),
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch packages',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getPackagesDetails'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == false) {
        throw ServerFailure(responseData['error'] ?? 'Failed to fetch packages');
      }

      final List<dynamic> packagesData = responseData['data'] ?? [];
      
      return packagesData
          .map((packageJson) => PackageModel.fromJson(packageJson))
          .toList();
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch packages: ${e.toString()}');
    }
  }

  @override
  Future<CurrentSubscriptionDataModel> getCurrentSubscriptions({
    required String subscriptionId,
    required String stripeCustomerId,
  }) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(getCurrentSubscriptionsQuery),
        variables: {
          'subscriptionId': subscriptionId,
          'stripeCustomerId': stripeCustomerId,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch active subscriptions',
        );
      }

      final responseData = result.data?['getCurrentSubscriptions'];
      
      if (responseData == null || responseData['success'] == 0 || responseData['success'] == false) {
        throw ServerFailure(responseData?['error'] ?? 'Failed to fetch active subscriptions');
      }

      final resultData = responseData['result'];
      if (resultData == null) {
        throw const ServerFailure('Subscription data not found');
      }

      return CurrentSubscriptionDataModel.fromJson(resultData);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to fetch subscriptions: ${e.toString()}');
    }
  }

  @override
  Future<bool> addPaymentMethodForCustomer({
    required String stripeCustomerId,
    required String paymentMethodId,
  }) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(addPaymentMethodMutation),
        variables: {
          'stripeCustomerId': stripeCustomerId,
          'paymentMethodId': paymentMethodId,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to add payment method',
        );
      }

      final responseData = result.data?['addPaymentMethodForCustomer'];
      return responseData?['success'] == true;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to add payment method: ${e.toString()}');
    }
  }

  @override
  Future<bool> removePaymentMethodForCustomer({
    required String paymentMethodId,
  }) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(removePaymentMethodMutation),
        variables: {
          'paymentMethodId': paymentMethodId,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to remove payment method',
        );
      }

      final responseData = result.data?['removePaymentMethodForCustomer'];
      return responseData?['success'] == true;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to remove payment method: ${e.toString()}');
    }
  }
}
