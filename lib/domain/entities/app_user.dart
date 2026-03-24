import 'package:equatable/equatable.dart';
import 'user.dart';

class AppUser extends Equatable {
  final String id;
  final String? picture;
  final String? pseudonym;
  final String name;
  final String? jobTitle;
  final String username;
  final String email;
  final String status;
  final String createdAt;
  final int agentlimitchatassign;
  final int agentcommentlimit;
  final Designation? designation;
  final String? number;
  final String? pagesIdArray;
  final String? commentPages;
  final String? mainSuperAdminId;

  const AppUser({
    required this.id,
    this.picture,
    this.pseudonym,
    required this.name,
    this.jobTitle,
    required this.username,
    required this.email,
    required this.status,
    required this.createdAt,
    required this.agentlimitchatassign,
    required this.agentcommentlimit,
    this.designation,
    this.number,
    this.pagesIdArray,
    this.commentPages,
    this.mainSuperAdminId,
  });

  @override
  List<Object?> get props => [
        id,
        picture,
        pseudonym,
        name,
        jobTitle,
        username,
        email,
        status,
        createdAt,
        agentlimitchatassign,
        agentcommentlimit,
        designation,
        number,
        pagesIdArray,
        commentPages,
        mainSuperAdminId,
      ];
}

class UsersList extends Equatable {
  final List<AppUser> users;
  final bool hasNextPage;

  const UsersList({
    required this.users,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [users, hasNextPage];
}
