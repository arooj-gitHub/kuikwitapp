import 'package:equatable/equatable.dart';

class CannedResponse extends Equatable {
  final String id;
  final String short;
  final String long;
  final String mainSuperAdminId;
  final String agentId;
  final String? createdAt;
  final String type;

  const CannedResponse({
    required this.id,
    required this.short,
    required this.long,
    required this.mainSuperAdminId,
    required this.agentId,
    this.createdAt,
    required this.type,
  });

  @override
  List<Object?> get props => [
        id,
        short,
        long,
        mainSuperAdminId,
        agentId,
        createdAt,
        type,
      ];
}
