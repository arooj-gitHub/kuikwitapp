import '../../domain/entities/dashboard_user.dart';

class DashboardUserModel extends DashboardUser {
  const DashboardUserModel({
    required super.agentId,
    required super.username,
    super.picture,
    required super.loggedIn,
    required super.isOnline,
    required super.isConnected,
    required super.mainSuperAdminId,
    super.managerId,
  });

  factory DashboardUserModel.fromJson(Map<String, dynamic> json) {
    return DashboardUserModel(
      agentId: json['agentId'] is int ? json['agentId'] : int.tryParse(json['agentId']?.toString() ?? '0') ?? 0,
      username: json['username']?.toString() ?? '',
      picture: json['picture']?.toString(),
      loggedIn: json['loggedIn'] is int ? json['loggedIn'] : (json['loggedIn'] == true ? 1 : 0),
      isOnline: json['isOnline'] is int ? json['isOnline'] : (json['isOnline'] == true ? 1 : 0),
      isConnected: json['isConnected'] is int ? json['isConnected'] : (json['isConnected'] == true ? 1 : 0),
      mainSuperAdminId: json['mainSuperAdminId']?.toString() ?? '',
      managerId: json['managerId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agentId': agentId,
      'username': username,
      'picture': picture,
      'loggedIn': loggedIn,
      'isOnline': isOnline,
      'isConnected': isConnected,
      'mainSuperAdminId': mainSuperAdminId,
      'managerId': managerId,
    };
  }
}

class DashboardUsersListModel extends DashboardUsersList {
  const DashboardUsersListModel({
    required super.users,
    required super.count,
    required super.hasNextPage,
    required super.success,
    super.error,
  });

  factory DashboardUsersListModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    List<DashboardUserModel> usersList = [];
    
    if (data != null && data is List) {
      usersList = data.map((item) => DashboardUserModel.fromJson(item as Map<String, dynamic>)).toList();
    }

    return DashboardUsersListModel(
      users: usersList,
      count: json['count'] is int ? json['count'] : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
      hasNextPage: json['hasNextPage'] == true || json['hasNextPage'] == 1,
      success: json['success'] == true || json['success'] == 1,
      error: json['error']?.toString(),
    );
  }
}
