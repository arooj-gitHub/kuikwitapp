import 'package:graphql_flutter/graphql_flutter.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<Map<String, dynamic>> signUp(String email, String password, String name);
  Future<Map<String, dynamic>> facebookBusinessLogin(String accessToken);
  Future<Map<String, dynamic>> instagramLogin(String code);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  AuthRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    const String mutation = r'''
      mutation Login($email: String!, $password: String!) {
        login(email: $email, password: $password) {
          id
          username
          name
          accessToken
          refreshToken
          email
          picture
          mainSuperAdminId
          plans
          hasTrial
          endDate
          stripe_id
          subscriptionId
          stripe_subscription_status
          message
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'email': email,
          'password': password,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    return result.data?['login'];
  }

  @override
  Future<Map<String, dynamic>> signUp(String email, String password, String name) async {
    const String mutation = r'''
      mutation Signup($email: String!, $password: String!, $name: String!) {
        signup(email: $email, password: $password, name: $name) {
          success
          error
          message
          result
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'email': email,
          'password': password,
          'name': name,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    return result.data?['signup'];
  }

  @override
  Future<Map<String, dynamic>> facebookBusinessLogin(String accessToken) async {
    const String mutation = r'''
      mutation facebookBusinessLogin($accesstoken: String!) {
        facebookBusinessLogin(accesstoken: $accesstoken) {
          success
          result
          error
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'accesstoken': accessToken,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    return result.data?['facebookBusinessLogin'];
  }

  @override
  Future<Map<String, dynamic>> instagramLogin(String code) async {
    const String mutation = r'''
      mutation instagramLogin($code: String!) {
        instagramLogin(code: $code) {
          success
          error
          result
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'code': code,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    return result.data?['instagramLogin'];
  }
}
