import 'package:equatable/equatable.dart';

class ChatCountPerPagePerDay extends Equatable {
  final String date;
  final String pageId;
  final String source;
  final String pageName;
  final int count;

  const ChatCountPerPagePerDay({
    required this.date,
    required this.pageId,
    required this.source,
    required this.pageName,
    required this.count,
  });

  @override
  List<Object?> get props => [date, pageId, source, pageName, count];
}
