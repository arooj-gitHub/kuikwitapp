import 'package:equatable/equatable.dart';

class ChatCount extends Equatable {
  final int count;
  final bool success;
  final String? error;

  const ChatCount({
    required this.count,
    required this.success,
    this.error,
  });

  @override
  List<Object?> get props => [count, success, error];
}
