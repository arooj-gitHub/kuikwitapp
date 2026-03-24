import 'package:equatable/equatable.dart';

class DashboardUser extends Equatable {
  final int agentId;
  final String username;
  final String? picture;
  final int loggedIn;
  final int isOnline;
  final int isConnected;
  final String mainSuperAdminId;
  final String? managerId;

  const DashboardUser({
    required this.agentId,
    required this.username,
    this.picture,
    required this.loggedIn,
    required this.isOnline,
    required this.isConnected,
    required this.mainSuperAdminId,
    this.managerId,
  });

  @override
  List<Object?> get props => [
        agentId,
        username,
        picture,
        loggedIn,
        isOnline,
        isConnected,
        mainSuperAdminId,
        managerId,
      ];
}

class DashboardUsersList extends Equatable {
  final List<DashboardUser> users;
  final int count;
  final bool hasNextPage;
  final bool success;
  final String? error;

  const DashboardUsersList({
    required this.users,
    required this.count,
    required this.hasNextPage,
    required this.success,
    this.error,
  });

  @override
  List<Object?> get props => [users, count, hasNextPage, success, error];
}
