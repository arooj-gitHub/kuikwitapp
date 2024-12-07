
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/helper_functions.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key,required this.email,required this.randomCode});
  final String email;
  final String randomCode;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  static const String verifyCodeMutation = """
  mutation VerifyCode(\$email: String!, \$randomCode: String!) {
    verifyCode(email: \$email, randomCode: \$randomCode) {
      id
      username
      pseudonym
      name
      status
      accessToken
      refreshToken
      designation {
        id
        name
        paneltype
      }
      managerId
      email
      number
      picture
      settings
      labels
      pagesData
      pages
      switchaccountsettings
      onlineStatus
      isUserLoggedIn
      mainSuperAdminId
      message
    }
  }
""";
  Future<void> verifyCode(String email, String randomCode, BuildContext context) async {
    final GraphQLClient client = GraphQLProvider.of(context).value;

    final MutationOptions options = MutationOptions(
      document: gql(verifyCodeMutation),
      variables: {
        'email': widget.email,
        'randomCode': widget.randomCode,
      },
    );
    final QueryResult result = await client.mutate(options);
    if (result.hasException) {
      print('Verification Error: ${result.exception.toString()}');
      return;
    }
    final data = result.data?['verifyCode'];
    HelperFunctions.saveUserData(data);
  }

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
