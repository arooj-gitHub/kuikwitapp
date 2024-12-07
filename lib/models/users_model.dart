import 'dart:convert';

class User {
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

  User({
    required this.id,
    required this.username,
    required this.pseudonym,
    required this.name,
    required this.status,
    required this.accessToken,
    required this.refreshToken,
    this.designation,
    this.managerId,
    required this.email,
    this.number,
    this.picture,
    this.labels,
    this.pages,
    this.mainSuperAdminId,
  });

  // Factory constructor to create a User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      pseudonym: json['pseudonym'],
      name: json['name'],
      status: json['status'],
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      designation: json['designation'] != null
          ? Designation.fromJson(json['designation'])
          : null,
      managerId: json['managerId'],
      email: json['email'],
      number: json['number'],
      picture: json['picture'],
      labels: json['labels'] != null
          ? (jsonDecode(json['labels']) as List)
          .map((e) => Label.fromJson(e))
          .toList()
          : null,
      pages: json['pages'] != null
          ? (jsonDecode(json['pages']) as List<dynamic>)
          .map((e) => e.toString())
          .toList()
          : null,
      mainSuperAdminId: json['mainSuperAdminId'],
    );
  }

  // Convert User object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'pseudonym': pseudonym,
      'name': name,
      'status': status,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'designation': designation?.toJson(),
      'managerId': managerId,
      'email': email,
      'number': number,
      'picture': picture,
      'labels': labels?.map((e) => e.toJson()).toList(),
      'pages': pages != null ? jsonEncode(pages) : null,
      'mainSuperAdminId': mainSuperAdminId,
    };
  }
}

class Designation {
  final String id;
  final String name;
  final String panelType;

  Designation({
    required this.id,
    required this.name,
    required this.panelType,
  });

  factory Designation.fromJson(Map<String, dynamic> json) {
    return Designation(
      id: json['id'],
      name: json['name'],
      panelType: json['paneltype'],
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

class Label {
  final String id;
  final String text;
  final int count;
  final String? createdBy;
  final String? dateOfCreation;

  Label({
    required this.id,
    required this.text,
    required this.count,
    this.createdBy,
    this.dateOfCreation,
  });

  factory Label.fromJson(Map<String, dynamic> json) {
    return Label(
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
