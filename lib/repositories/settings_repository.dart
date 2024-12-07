class SettingRepository{
  static const String addTwilioPhoneNumberMutation = r'''
  mutation addTwilioPhoneNumber($accountSID: String!, $authToken: String!, $phoneNumber: String!) {
    addTwilioPhoneNumber(accountSID: $accountSID, authToken: $authToken, phoneNumber: $phoneNumber) {
      success
      error
      result
    }
  }
''';

  static const String connectTwilioPhoneNumberMutation = r'''
  mutation connectTwilioPhoneNumber($accountSID: String!, $authToken: String!, $phoneNumber: String!) {
    connectTwilioPhoneNumber(accountSID: $accountSID, authToken: $authToken, phoneNumber: $phoneNumber) {
      success
      error
      result
    }
  }
''';

  static const String disconnectTwilioPhoneNumberMutation = r'''
  mutation disconnectTwilioPhoneNumber($accountSID: String!, $authToken: String!, $phoneNumber: String!) {
    disconnectTwilioPhoneNumber(accountSID: $accountSID, authToken: $authToken, phoneNumber: $phoneNumber) {
      success
      error
      result
    }
  }
''';

  static const String fetchCannedResponsesQuery = """
  query {
    getUserCannedResponses(
      mainSuperAdminId: 100,
      agentId: 100,
      type: "generic",
      search: "water"
    ) {
      id
      short
      long
      mainSuperAdminId
      agentId
      type
      createdAt
      updatedAt
    }
  }
  """;

  static const String addUserCannedResponseMutation = r'''
  mutation addUserCannedResponse($mainSuperAdminId: Int!, $agentId: Int!, $type: String!, $short: String!, $long: String!) {
    addUserCannedResponse(mainSuperAdminId: $mainSuperAdminId, agentId: $agentId, type: $type, short: $short, long: $long) {
      success
      error
      result
    }
  }
''';

  static const String updateUserCannedResponseMutation = r'''
  mutation updateUserCannedResponse($responseId: Int!, $short: String!, $long: String!) {
    updateUserCannedResponse(responseId: $responseId, short: $short, long: $long) {
      success
      error
      result
    }
  }
''';

 static const String removeUserCannedResponseMutation = r'''
  mutation removeUserCannedResponse($responseId: Int!) {
    removeUserCannedResponse(responseId: $responseId) {
      success
      error
      result
    }
  }
''';

  static const String addTwilioConfigurationMutation = r'''
  mutation addTwilioConfiguration($accountSID: String!, $authToken: String!) {
    addTwilioConfiguration(accountSID: $accountSID, authToken: $authToken) {
      success
      error
      result
    }
  }
''';

  static const String getUserLabelsQuery = r'''
  query getUserLabels($mainSuperAdminId: Int!, $agentId: Int!, $type: String!, $search: String!) {
    getUserLabels(mainSuperAdminId: $mainSuperAdminId, agentId: $agentId, type: $type, search: $search) {
      id
      label
      mainSuperAdminId
      agentId
      author
      type
      createdAt
      updatedAt
    }
  }
''';

 static const String addUserLabelMutation = r'''
  mutation addUserLabel($mainSuperAdminId: Int!, $agentId: Int!, $label: String!, $type: String!, $author: String!) {
    addUserLabel(mainSuperAdminId: $mainSuperAdminId, agentId: $agentId, label: $label, type: $type, author: $author) {
      success
      error
      result
    }
  }
''';

  static const String updateUserLabelMutation = r'''
  mutation updateUserLabel($labelId: Int!, $label: String!) {
    updateUserLabel(labelId: $labelId, label: $label) {
      success
      error
      result
    }
  }
''';

  static const String removeUserLabelMutation = r'''
  mutation removeUserLabel($labelId: Int!) {
    removeUserLabel(labelId: $labelId) {
      success
      error
      result
    }
  }
''';

  static const String logoutMutation = r'''
mutation {
  logout {
    success
    error
    result
  }
}
''';


}