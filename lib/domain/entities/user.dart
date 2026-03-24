import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String? id;
  final String? username;
  final String? pseudonym;
  final String? name;
  final String? status;
  final String? accessToken;
  final String? refreshToken;
  final Designation? designation;
  final String? managerId;
  final String? email;
  final String? number;
  final String? picture;
  final List<Label>? labels;
  final List<String>? pages;
  final String? mainSuperAdminId;
  // New fields from Me query
  final Map<String, dynamic>? settings;
  final String? pagesData;
  final String? commentPages;
  final Map<String, dynamic>? switchaccountsettings;
  final bool? onlineStatus;
  final String? stripeId;
  final String? plans;
  final String? hasTrial;
  final String? endDate;
  final int? verified;
  final String? facebookId;
  final String? subscriptionId;
  final int? currentCount;
  final int? maxCount;
  final int? currentDeletedCount;
  final String? stripeSubscriptionStatus;
  final String? newPlan;
  final String? newPlanStatus;

  const User({
    this.id,
    this.username,
    this.pseudonym,
    this.name,
    this.status,
    this.accessToken,
    this.refreshToken,
    this.designation,
    this.managerId,
    this.email,
    this.number,
    this.picture,
    this.labels,
    this.pages,
    this.mainSuperAdminId,
    this.settings,
    this.pagesData,
    this.commentPages,
    this.switchaccountsettings,
    this.onlineStatus,
    this.stripeId,
    this.plans,
    this.hasTrial,
    this.endDate,
    this.verified,
    this.facebookId,
    this.subscriptionId,
    this.currentCount,
    this.maxCount,
    this.currentDeletedCount,
    this.stripeSubscriptionStatus,
    this.newPlan,
    this.newPlanStatus,
  });

  @override
  List<Object?> get props => [
        id,
        username,
        pseudonym,
        name,
        status,
        accessToken,
        refreshToken,
        designation,
        managerId,
        email,
        number,
        picture,
        labels,
        pages,
        mainSuperAdminId,
        settings,
        pagesData,
        commentPages,
        switchaccountsettings,
        onlineStatus,
        stripeId,
        plans,
        hasTrial,
        endDate,
        verified,
        facebookId,
        subscriptionId,
        currentCount,
        maxCount,
        currentDeletedCount,
        stripeSubscriptionStatus,
        newPlan,
        newPlanStatus,
      ];
}

class Designation extends Equatable {
  final String? id;
  final String? name;
  final String? panelType;

  const Designation({
    this.id,
    this.name,
    this.panelType,
  });

  @override
  List<Object?> get props => [id, name, panelType];
}

class Label extends Equatable {
  final String id;
  final String text;
  final int count;
  final String? createdBy;
  final String? dateOfCreation;

  const Label({
    required this.id,
    required this.text,
    required this.count,
    this.createdBy,
    this.dateOfCreation,
  });

  @override
  List<Object?> get props => [id, text, count, createdBy, dateOfCreation];
}
