import '../../domain/entities/label.dart';

class LabelModel extends Label {
  const LabelModel({
    required super.id,
    required super.label,
    required super.mainSuperAdminId,
    required super.agentId,
    super.createdAt,
    required super.author,
    required super.type,
  });

  factory LabelModel.fromJson(Map<String, dynamic> json) {
    return LabelModel(
      id: json['id']?.toString() ?? '',
      label: json['label'] ?? '',
      mainSuperAdminId: json['mainSuperAdminId']?.toString() ?? '',
      agentId: json['agentId']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
      author: json['author'] ?? '',
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'mainSuperAdminId': mainSuperAdminId,
      'agentId': agentId,
      'createdAt': createdAt,
      'author': author,
      'type': type,
    };
  }
}
