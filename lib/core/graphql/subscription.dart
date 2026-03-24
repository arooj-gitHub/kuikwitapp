/// GraphQL Subscription Definitions
class GraphQLSubscriptions {

  // ---------- Dashboard Subscriptions ----------

  static const String subscriptionDataChanged = r'''
    subscription subscriptiondatachanged {
      subscriptiondatachanged {
        success
        error
        data {
          username
          picture
          isOnline
          isConnected
          loggedIn
        }
        count
      }
    }
  ''';

  static const String pendingChatCountChanged = r'''
    subscription pendingchatcountchanged {
      pendingchatcountchanged {
        success
        error
        result
      }
    }
  ''';

  // ---------- Inbox Subscriptions ----------

  static const String inboxDetailAdded = r'''
    subscription InboxDetailAdded {
      inboxdetailadded {
        id
        inboxId
        messagetimestamp
        agentId
        customerName
        customerPicture
        messagetext
        customerId
        pageId
        messageId
        read
        pageName
        accesstoken
        labels
        source
        chatorder
        salesDone
      }
    }
  ''';

  static const String inboxDetailChanged = r'''
    subscription inboxdetailchanged {
      inboxdetailchanged {
        id
        inboxId
        messagetimestamp
        messagetext
        customerId
        pageId
        read
      }
    }
  ''';

  static const String inboxChatClosed = r'''
    subscription inboxchatclosed {
      inboxchatclosed {
        messagetimestamp
        messagetext
        customerId
        pageId
        marknottoaddinchatcircle
      }
    }
  ''';

  static const String inboxLabelAdded = r'''
    subscription inboxlabeladded {
      inboxlabeladded {
        messagetimestamp
        label
        customerId
        pageId
      }
    }
  ''';

  static const String inboxLabelRemoved = r'''
    subscription inboxlabelremoved {
      inboxlabelremoved {
        messagetimestamp
        label
        customerId
        pageId
      }
    }
  ''';

  // ---------- Chat Subscriptions ----------

  static const String chatDetailAdded = r'''
    subscription chatdetailadded {
      chatdetailadded {
        id
        inbox_id
        customerId
        pageId
        messageId
        messagetext
        messagetimestamp
        messagetype
        agentId
        file
        mediatype
      }
    }
  ''';

  static const String chatDetailRemoved = r'''
    subscription chatdetailremoved {
      chatdetailremoved {
        customerId
        pageId
        messageId
        messagetext
        messagetimestamp
        messagetype
      }
    }
  ''';

  static const String deliveryStatusChanged = r'''
    subscription DeliveryStatusChanged {
      deliverystatuschanged {
   
    inboxId
    deliverytimestamp
    messageId
      }
    }
  ''';

  static const String receiptReadStatusChanged = r'''
    subscription ReceiptReadStatusChanged {
      receiptreadstatuschanged {
     inboxId
    receiptreadtimestamp
      }
    }
  ''';

  static const String markAllMessageChatRead = r'''
    subscription MarkAllMessageChatRead {
      markallmessagechatread {
        agentId
        customerId
        pageId
      }
    }
  ''';

  static const String notificationFound = r'''
    subscription notificationFound {
      notificationFound {
        success
        result
        error
      }
    }
  ''';
}
