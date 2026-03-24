import '../../domain/entities/app_user.dart';
import 'user_model.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    super.picture,
    super.pseudonym,
    required super.name,
    super.jobTitle,
    required super.username,
    required super.email,
    required super.status,
    required super.createdAt,
    required super.agentlimitchatassign,
    required super.agentcommentlimit,
    super.designation,
    super.number,
    super.pagesIdArray,
    super.commentPages,
    super.mainSuperAdminId,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      id: json['id']?.toString() ?? '',
      picture: json['picture'],
      pseudonym: json['pseudonym'],
      name: json['name'] ?? '',
      jobTitle: json['jobTitle'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      agentlimitchatassign: json['agentlimitchatassign'] as int? ?? 0,
      agentcommentlimit: json['agentcommentlimit'] as int? ?? 0,
      designation: json['designation'] != null
          ? DesignationModel.fromJson(json['designation'])
          : null,
      number: json['number'],
      pagesIdArray: json['pagesIdArray'],
      commentPages: json['commentPages'],
      mainSuperAdminId: json['mainSuperAdminId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'picture': picture,
      'pseudonym': pseudonym,
      'name': name,
      'jobTitle': jobTitle,
      'username': username,
      'email': email,
      'status': status,
      'createdAt': createdAt,
      'agentlimitchatassign': agentlimitchatassign,
      'agentcommentlimit': agentcommentlimit,
      'designation': designation != null
          ? (designation as DesignationModel).toJson()
          : null,
      'number': number,
      'pagesIdArray': pagesIdArray,
      'commentPages': commentPages,
      'mainSuperAdminId': mainSuperAdminId,
    };
  }
}

class UsersListModel extends UsersList {
  const UsersListModel({
    required super.users,
    required super.hasNextPage,
  });

  factory UsersListModel.fromJson(Map<String, dynamic> json) {
    // Handle users array - could be null, empty, or a list
    List<dynamic> usersData = [];
    if (json['users'] != null) {
      if (json['users'] is List) {
        usersData = json['users'] as List<dynamic>;
      } else if (json['users'] is String && json['users'].toString().trim().isEmpty == false) {
        // Try to parse if it's a string representation
        try {
          usersData = [];
        } catch (e) {
          usersData = [];
        }
      }
    }

    // Handle hasNextPage - could be bool, string, or null
    bool hasNextPage = false;
    if (json['hasNextPage'] != null) {
      if (json['hasNextPage'] is bool) {
        hasNextPage = json['hasNextPage'] as bool;
      } else if (json['hasNextPage'] is String) {
        hasNextPage = json['hasNextPage'].toString().toLowerCase() == 'true';
      } else {
        hasNextPage = false;
      }
    }

    final parsedUsers = usersData
        .map((userJson) {
          try {
            final user = AppUserModel.fromJson(userJson as Map<String, dynamic>);
            return user;
          } catch (e) {
            rethrow;
          }
        })
        .toList();

    return UsersListModel(
      users: parsedUsers,
      hasNextPage: hasNextPage,
    );
  }
}
