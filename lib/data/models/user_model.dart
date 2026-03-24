import 'dart:convert';
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    super.id,
    super.username,
    super.pseudonym,
    super.name,
    super.status,
    super.accessToken,
    super.refreshToken,
    super.designation,
    super.managerId,
    super.email,
    super.number,
    super.picture,
    super.labels,
    super.pages,
    super.mainSuperAdminId,
    super.settings,
    super.pagesData,
    super.commentPages,
    super.switchaccountsettings,
    super.onlineStatus,
    super.stripeId,
    super.plans,
    super.hasTrial,
    super.endDate,
    super.verified,
    super.facebookId,
    super.subscriptionId,
    super.currentCount,
    super.maxCount,
    super.currentDeletedCount,
    super.stripeSubscriptionStatus,
    super.newPlan,
    super.newPlanStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      username: json['username'],
      pseudonym: json['pseudonym'],
      name: json['name'],
      status: json['status'],
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      designation: json['designation'] != null
          ? DesignationModel.fromJson(json['designation'])
          : null,
      managerId: json['managerId']?.toString(),
      email: json['email'],
      number: json['number'],
      picture: json['picture'],
      labels: json['labels'] != null
          ? (jsonDecode(json['labels']) as List)
              .map((e) => LabelModel.fromJson(e))
              .toList()
          : null,
      pages: json['pages'] != null
          ? (json['pages'] is String && json['pages'].toString().startsWith('['))
          ? (jsonDecode(json['pages']) as List<dynamic>)
              .map((e) => e.toString())
              .toList()
              : (json['pages'] is List)
                  ? (json['pages'] as List<dynamic>)
                      .map((e) => e.toString())
                      .toList()
                  : null
          : null,
      mainSuperAdminId: json['mainSuperAdminId']?.toString(),
      settings: json['settings'] as Map<String, dynamic>?,
      pagesData: json['pagesData'],
      commentPages: json['commentPages'],
      switchaccountsettings: json['switchaccountsettings'] as Map<String, dynamic>?,
      onlineStatus: json['onlineStatus'] as bool?,
      stripeId: json['stripe_id'],
      plans: json['plans'],
      hasTrial: json['hasTrial']?.toString(),
      endDate: json['endDate'],
      verified: json['verified'] as int?,
      facebookId: json['facebookId'],
      subscriptionId: json['subscriptionId'],
      currentCount: json['currentCount'] as int?,
      maxCount: json['maxCount'] as int?,
      currentDeletedCount: json['currentDeletedCount'] as int?,
      stripeSubscriptionStatus: json['stripe_subscription_status'],
      newPlan: json['new_plan'],
      newPlanStatus: json['new_plan_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'pseudonym': pseudonym,
      'name': name,
      'status': status,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'designation': designation != null ? (designation as DesignationModel).toJson() : null,
      'managerId': managerId,
      'email': email,
      'number': number,
      'picture': picture,
      'labels': labels?.map((e) => (e as LabelModel).toJson()).toList(),
      'pages': pages != null ? jsonEncode(pages) : null,
      'mainSuperAdminId': mainSuperAdminId,
      'settings': settings,
      'pagesData': pagesData,
      'commentPages': commentPages,
      'switchaccountsettings': switchaccountsettings,
      'onlineStatus': onlineStatus,
      'stripe_id': stripeId,
      'plans': plans,
      'hasTrial': hasTrial,
      'endDate': endDate,
      'verified': verified,
      'facebookId': facebookId,
      'subscriptionId': subscriptionId,
      'currentCount': currentCount,
      'maxCount': maxCount,
      'currentDeletedCount': currentDeletedCount,
      'stripe_subscription_status': stripeSubscriptionStatus,
      'new_plan': newPlan,
      'new_plan_status': newPlanStatus,
    };
  }
}

class DesignationModel extends Designation {
  const DesignationModel({
    super.id,
    super.name,
    super.panelType,
  });

  factory DesignationModel.fromJson(Map<String, dynamic> json) {
    return DesignationModel(
      id: json['id']?.toString(),
      name: json['name'],
      panelType: json['paneltype'] ?? json['panelType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'paneltype': panelType,
    };
  }
}

class LabelModel extends Label {
  const LabelModel({
    required super.id,
    required super.text,
    required super.count,
    super.createdBy,
    super.dateOfCreation,
  });

  factory LabelModel.fromJson(Map<String, dynamic> json) {
    return LabelModel(
      id: json['id'].toString(),
      text: json['text'],
      count: json['count'],
      createdBy: json['createdBy'],
      dateOfCreation: json['dateOfcreation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'count': count,
      'createdBy': createdBy,
      'dateOfcreation': dateOfCreation,
    };
  }
}
