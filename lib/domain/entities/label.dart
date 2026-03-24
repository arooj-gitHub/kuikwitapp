import 'package:equatable/equatable.dart';

class Label extends Equatable {
  final String id;
  final String label;
  final String mainSuperAdminId;
  final String agentId;
  final String? createdAt;
  final String author;
  final String type;

  const Label({
    required this.id,
    required this.label,
    required this.mainSuperAdminId,
    required this.agentId,
    this.createdAt,
    required this.author,
    required this.type,
  });

  @override
  List<Object?> get props => [
        id,
        label,
        mainSuperAdminId,
        agentId,
        createdAt,
        author,
        type,
      ];
}
