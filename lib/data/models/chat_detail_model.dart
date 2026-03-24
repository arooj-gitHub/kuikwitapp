class ChatDetail {
  final String id;
  final String? messageId;
  final String source;
  final String? messagetext;
  final String messagetimestamp;
  final String customerName;
  final String? customerPicture;
  final int read;
  final String? labels;
  final String? marknottoaddinchatcircle;
  final String chatorder;
  final String? salesDone;
  final String customerId;
  final String? pageId;
  final String? pageName;
  final String? accesstoken;
  final String agentId;

  ChatDetail({
    required this.id,
    this.messageId,
    required this.source,
    this.messagetext,
    required this.messagetimestamp,
    required this.customerName,
    this.customerPicture,
    required this.read,
    this.labels,
    this.marknottoaddinchatcircle,
    required this.chatorder,
    this.salesDone,
    required this.customerId,
    this.pageId,
    this.pageName,
    this.accesstoken,
    required this.agentId,
  });

  factory ChatDetail.fromJson(Map<String, dynamic> json) {
    return ChatDetail(
      id: json['id']?.toString() ?? '',
      messageId: json['messageId']?.toString(),
      source: json['source'] ?? '',
      messagetext: json['messagetext']?.toString(),
      messagetimestamp: json['messagetimestamp']?.toString() ?? '',
      customerName: json['customerName'] ?? '',
      customerPicture: json['customerPicture']?.toString(),
      read: json['read'] is int ? json['read'] : (json['read'] == '1' || json['read'] == true ? 1 : 0),
      labels: json['labels']?.toString(),
      marknottoaddinchatcircle: json['marknottoaddinchatcircle']?.toString(),
      chatorder: json['chatorder']?.toString() ?? '',
      salesDone: json['salesDone']?.toString(),
      customerId: json['customerId']?.toString() ?? '',
      pageId: json['pageId']?.toString(),
      pageName: json['pageName']?.toString(),
      accesstoken: json['accesstoken']?.toString(),
      agentId: json['agentId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'messageId': messageId,
      'source': source,
      'messagetext': messagetext,
      'messagetimestamp': messagetimestamp,
      'customerName': customerName,
      'customerPicture': customerPicture,
      'read': read,
      'labels': labels,
      'marknottoaddinchatcircle': marknottoaddinchatcircle,
      'chatorder': chatorder,
      'salesDone': salesDone,
      'customerId': customerId,
      'pageId': pageId,
      'pageName': pageName,
      'accesstoken': accesstoken,
      'agentId': agentId,
    };
  }
}

class ChatListResponse {
  final List<ChatDetail> chatDetails;
  final String? nextCursor;
  final bool hasNextPage;
  final int dataCounts;

  ChatListResponse({
    required this.chatDetails,
    this.nextCursor,
    required this.hasNextPage,
    required this.dataCounts,
  });

  factory ChatListResponse.fromJson(Map<String, dynamic> json) {
    final chatDetailsList = json['chatDetails'] as List<dynamic>? ?? [];
    return ChatListResponse(
      chatDetails: chatDetailsList.map((item) => ChatDetail.fromJson(item as Map<String, dynamic>)).toList(),
      nextCursor: json['nextCursor']?.toString(),
      hasNextPage: json['hasNextPage'] == true || json['hasNextPage'] == 1,
      dataCounts: json['dataCounts'] is int ? json['dataCounts'] : int.tryParse(json['dataCounts']?.toString() ?? '0') ?? 0,
    );
  }
}

class ChatMessage {
  final String id;
  final String? number;
  final String? whatsappNumberId;
  final String? replyId;
  final String? messageId;
  final String? messagetext;
  final String messagetimestamp;
  final String messagetype; // 'incoming' or 'outgoing'
  final String agentId;
  final String? deliverytimestamp;
  final String? receiptreadtimestamp;
  final String? file;
  final String? mediatype;
  final String? customerId;
  final String? pageId;
  final String inbox_id;
  final String success;

  ChatMessage({
    required this.id,
    this.number,
    this.whatsappNumberId,
    this.replyId,
    this.messageId,
    this.messagetext,
    required this.messagetimestamp,
    required this.messagetype,
    required this.agentId,
    this.deliverytimestamp,
    this.receiptreadtimestamp,
    this.file,
    this.mediatype,
    this.customerId,
    this.pageId,
    required this.inbox_id,
    required this.success,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      number: json['number']?.toString(),
      whatsappNumberId: json['whatsappNumberId']?.toString(),
      replyId: json['replyId']?.toString(),
      messageId: json['messageId']?.toString(),
      messagetext: json['messagetext']?.toString(),
      messagetimestamp: json['messagetimestamp']?.toString() ?? '',
      messagetype: json['messagetype'] ?? 'incoming',
      agentId: json['agentId']?.toString() ?? '',
      deliverytimestamp: json['deliverytimestamp']?.toString(),
      receiptreadtimestamp: json['receiptreadtimestamp']?.toString(),
      file: json['file']?.toString(),
      mediatype: json['mediatype']?.toString(),
      customerId: json['customerId']?.toString(),
      pageId: json['pageId']?.toString(),
      inbox_id: json['inbox_id']?.toString() ?? '',
      success: json['success']?.toString() ?? '',
    );
  }

  ChatMessage copyWith({
    String? id,
    String? number,
    String? whatsappNumberId,
    String? replyId,
    String? messageId,
    String? messagetext,
    String? messagetimestamp,
    String? messagetype,
    String? agentId,
    String? deliverytimestamp,
    String? receiptreadtimestamp,
    String? file,
    String? mediatype,
    String? customerId,
    String? pageId,
    String? inbox_id,
    String? success,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      number: number ?? this.number,
      whatsappNumberId: whatsappNumberId ?? this.whatsappNumberId,
      replyId: replyId ?? this.replyId,
      messageId: messageId ?? this.messageId,
      messagetext: messagetext ?? this.messagetext,
      messagetimestamp: messagetimestamp ?? this.messagetimestamp,
      messagetype: messagetype ?? this.messagetype,
      agentId: agentId ?? this.agentId,
      deliverytimestamp: deliverytimestamp ?? this.deliverytimestamp,
      receiptreadtimestamp: receiptreadtimestamp ?? this.receiptreadtimestamp,
      file: file ?? this.file,
      mediatype: mediatype ?? this.mediatype,
      customerId: customerId ?? this.customerId,
      pageId: pageId ?? this.pageId,
      inbox_id: inbox_id ?? this.inbox_id,
      success: success ?? this.success,
    );
  }
}

class CompleteChatResponse {
  final String source;
  final List<ChatMessage> chats;

  CompleteChatResponse({
    required this.source,
    required this.chats,
  });

  factory CompleteChatResponse.fromJson(Map<String, dynamic> json) {
    final chatsList = json['chats'] as List<dynamic>? ?? [];
    return CompleteChatResponse(
      source: json['source'] ?? '',
      chats: chatsList.map((item) => ChatMessage.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}

class AddChatResponse {
  final int success;
  final String? error;
  final String? result;

  AddChatResponse({
    required this.success,
    this.error,
    this.result,
  });

  factory AddChatResponse.fromJson(Map<String, dynamic> json) {
    return AddChatResponse(
      success: json['success'] is int ? json['success'] : (json['success'] == '1' || json['success'] == true ? 1 : 0),
      error: json['error']?.toString(),
      result: json['result']?.toString(),
    );
  }
}

class SmsDetail {
  final String customerId;
  final String? messageId;
  final String? messagetext;
  final String messagetimestamp;
  final String messagetype;
  final String agentId;
  final String? phoneNumber;

  SmsDetail({
    required this.customerId,
    this.messageId,
    this.messagetext,
    required this.messagetimestamp,
    required this.messagetype,
    required this.agentId,
    this.phoneNumber,
  });

  /// ✅ fromJson factory
  factory SmsDetail.fromJson(Map<String, dynamic> json) {
    return SmsDetail(
      customerId: json['customerId']?.toString() ?? '',
      messageId: json['messageId']?.toString(),
      messagetext: json['messagetext']?.toString(),
      messagetimestamp: json['messagetimestamp']?.toString() ?? '',
      messagetype: json['messagetype']?.toString() ?? '',
      agentId: json['agentId']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
    );
  }

  /// Optional: toJson (recommended for consistency)
  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'messageId': messageId,
      'messagetext': messagetext,
      'messagetimestamp': messagetimestamp,
      'messagetype': messagetype,
      'agentId': agentId,
      'phoneNumber': phoneNumber,
    };
  }

  ChatMessage toChatMessage() {
    return ChatMessage(
      id: messageId ?? '',
      messagetimestamp: messagetimestamp,
      messagetype: messagetype,
      agentId: agentId,
      inbox_id: '',
      success: 'sent',
      messagetext: messagetext,
      messageId: messageId,
      customerId: customerId,
      number: phoneNumber,
    );
  }
}
