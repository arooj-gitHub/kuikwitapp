import '../../domain/entities/canned_response.dart';

class CannedResponseModel extends CannedResponse {
  const CannedResponseModel({
    required super.id,
    required super.short,
    required super.long,
    required super.mainSuperAdminId,
    required super.agentId,
    super.createdAt,
    required super.type,
  });

  factory CannedResponseModel.fromJson(Map<String, dynamic> json) {
    return CannedResponseModel(
      id: json['id']?.toString() ?? '',
      short: json['short'] ?? '',
      long: json['long'] ?? '',
      mainSuperAdminId: json['mainSuperAdminId']?.toString() ?? '',
      agentId: json['agentId']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'short': short,
      'long': long,
      'mainSuperAdminId': mainSuperAdminId,
      'agentId': agentId,
      'createdAt': createdAt,
      'type': type,
    };
  }
}
