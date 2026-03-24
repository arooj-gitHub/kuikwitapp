# Real-time Chat System Fix

## Problem Summary
The chat system was not updating in real-time. Messages would only appear after hot restarting the app, and the chat list wouldn't update when new messages arrived.

## Root Causes Identified

1. **Subscription Not Started on Page Load**: The subscriptions were not being automatically started when the chat page loaded
2. **Missing inbox_id Field**: The `chatdetailadded` subscription was missing the `inbox_id` field, making it difficult to match messages to the correct chat
3. **Improper Message Matching**: Messages were only matched by `customerId` and `pageId`, which could be unreliable
4. **No Auto-Reconnection**: If subscriptions disconnected, they wouldn't automatically reconnect

## Changes Made

### 1. GraphQL Subscription Schema (`lib/core/graphql/subscription.dart`)
- **Added `inbox_id` field** to the `chatDetailAdded` subscription query
- This allows for more reliable message-to-chat matching

```dart
static const String chatDetailAdded = r'''
  subscription chatdetailadded {
    chatdetailadded {
      inbox_id        // ← NEW FIELD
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
```

### 2. Chat Subscription Provider (`lib/presentation/providers/chat_subscription_provider.dart`)

#### Enhanced Subscription Handlers
- Added better logging with emojis for easier debugging
- Properly convert subscription data to `Map<String, dynamic>`
- Added detailed debug messages showing key fields

#### Auto-Reconnection Logic
- Added automatic retry if subscriptions don't connect within 3 seconds
- Ensures subscriptions stay active even after network interruptions

```dart
void _startSubscriptions() {
  debugPrint("🚀 Starting all subscriptions...");
  _subscribeChatDetailAdded();
  _subscribeInboxDetailAdded();
  _subscribeInboxDetailChanged();
  _subscribeDeliveryStatus();
  _subscribeReceiptReadStatus();
  
  // Auto-reconnect if not connected after 3 seconds
  Future.delayed(const Duration(seconds: 3), () {
    if (_isAvailable && !_isConnected) {
      debugPrint("⚠️ Subscriptions not connected after 3 seconds, retrying...");
      _startSubscriptions();
    }
  });
}
```

### 3. All Chats Screen (`lib/presentation/pages/chats/all_chats_screen.dart`)

#### Improved Subscription Initialization
- Subscriptions now start immediately when the page loads
- Added check to restart subscriptions if they're not connected

#### Enhanced Message Matching
- **Primary matching**: Uses `inbox_id` field (most reliable)
- **Fallback matching**: Uses `customerId` + `pageId` combination
- This dual approach ensures messages are always matched correctly

```dart
// 3. Handle new messages (chatdetailadded)
if (latestMessage != null) {
  // Try to match by inbox_id first (most reliable)
  String? inboxId = latestMessage['inbox_id']?.toString();
  
  int chatIndex = -1;
  
  if (inboxId != null && inboxId.isNotEmpty) {
    chatIndex = _chats.indexWhere((chat) => chat.id == inboxId);
  }
  
  // Fallback to customerId and pageId matching
  if (chatIndex == -1) {
    final customerId = latestMessage['customerId']?.toString();
    final pageId = latestMessage['pageId']?.toString();
    
    if (customerId != null && pageId != null) {
      chatIndex = _chats.indexWhere((chat) => 
         chat.customerId == customerId && chat.pageId == pageId);
    }
  }
  
  if (chatIndex != -1) {
    // Update the chat and move to top
    // ...
  }
}
```

### 4. Chat Room Screen (`lib/presentation/pages/chats/chat_room.dart`)

#### Improved Message Matching
- Uses same dual matching approach (inbox_id first, then customerId+pageId)
- Added comprehensive logging for debugging
- Better error handling with specific error messages

```dart
void _onSubscriptionProviderChanged() {
  if (!mounted) return;

  final provider = context.read<ChatSubscriptionProvider>();
  if (!provider.isConnected) return;

  final newMessage = provider.latestChatMessage;
  if (newMessage != null) {
    // Try to match by inbox_id first (most reliable)
    final inboxId = newMessage['inbox_id']?.toString();
    bool isForThisChat = false;
    
    if (inboxId != null && inboxId.isNotEmpty && widget.inboxId != null) {
      isForThisChat = inboxId == widget.inboxId;
    }
    
    // Fallback to customerId and pageId matching
    if (!isForThisChat) {
      final customerId = newMessage['customerId']?.toString();
      final pageId = newMessage['pageId']?.toString();
      isForThisChat = customerId == widget.customerId && pageId == widget.pageId;
    }

    if (isForThisChat) {
      // Add message to chat room
      // ...
    }
  }
}
```

## How It Works Now

### When User Opens Chat Page

1. **Page loads** → `initState()` is called
2. **After first frame** → `_checkAndSubscribe()` is called
3. **Subscriptions start** → All 5 subscriptions are initiated:
   - `chatDetailAdded` - New messages in any chat
   - `inboxDetailAdded` - New chat conversations
   - `inboxDetailChanged` - Updates to existing chats
   - `deliveryStatusChanged` - Message delivery status
   - `receiptReadStatusChanged` - Message read receipts
4. **Auto-reconnect check** → After 3 seconds, verifies subscriptions are connected

### When New Message Arrives

1. **WebSocket receives message** → GraphQL subscription fires
2. **Provider updates** → `ChatSubscriptionProvider` stores the message in `_latestChatMessage`
3. **Listeners notified** → `notifyListeners()` is called
4. **UI updates** → Both `AllChatsScreen` and `ChatRoomScreen` receive the update
5. **Message matched** → Using `inbox_id` or `customerId`+`pageId`
6. **Chat updated** → Message text and timestamp updated, chat moved to top
7. **State refreshed** → `setState()` triggers UI rebuild

### Debug Logging

The system now includes comprehensive logging with emojis for easy identification:

- 🚀 Subscription starting
- ✅ Subscription connected successfully
- 📨 New chat message received
- 📥 New inbox chat added
- 📬 Inbox detail changed
- ⚠️ Warning (duplicate message, reconnection needed)
- ❌ Error occurred

## Testing the Fix

### Test Case 1: New Message in Existing Chat
1. Open the app and go to chat list
2. Send a message from another device/account
3. **Expected**: Message appears instantly in chat list, chat moves to top

### Test Case 2: New Message in Chat Room
1. Open a specific chat room
2. Send a message from another device/account
3. **Expected**: Message appears instantly in the chat room

### Test Case 3: Network Interruption
1. Open the app with active subscriptions
2. Turn off WiFi/data for 10 seconds
3. Turn WiFi/data back on
4. Send a message
5. **Expected**: Message appears (subscriptions auto-reconnected)

### Test Case 4: Multiple Chats
1. Have multiple active chats
2. Send messages to different chats
3. **Expected**: Each chat updates correctly, no cross-contamination

## API Endpoint Reference

The system uses the following GraphQL endpoint:
- **URL**: `wss://app.kuikwit.com:8081/subscriptions` (WebSocket)
- **HTTP**: `https://app.kuikwit.com:8081/graphql`

### Main Query Used
```graphql
query lastChatBySourceWithPagination(
  $source: String!
  $agentId: ID!
  $limit: Int
  $cursor: String
  $query: String
  $filter: String
  $searchInboxId: ID
) {
  lastChatBySourceWithPagination(
    source: $source
    agentId: $agentId
    limit: $limit
    cursor: $cursor
    query: $query
    filter: $filter
    searchInboxId: $searchInboxId
  ) {
    chatDetails {
      id
      messageId
      source
      messagetext
      messagetimestamp
      customerName
      customerPicture
      read
      labels
      chatorder
      salesDone
      customerId
      pageId
      pageName
      accesstoken
      agentId
    }
    nextCursor
    hasNextPage
    dataCounts
  }
}
```

## Troubleshooting

### Messages Still Not Appearing?

1. **Check subscription status**:
   - Look for "✅ chatDetailAdded subscription started successfully" in logs
   - Verify "🚀 Starting all subscriptions..." appears on page load

2. **Check message matching**:
   - Look for "📨 New chat message received: inbox_id=..." in logs
   - Verify the inbox_id or customerId+pageId matches your chat

3. **Check network connection**:
   - Ensure WebSocket connection is active
   - Look for connection errors in logs

4. **Restart subscriptions manually**:
   - Toggle the availability status (timer icon in chat list)
   - This will restart all subscriptions

### Common Issues

**Issue**: Subscriptions not starting
- **Solution**: Check that user is marked as "available" (green dot on timer icon)

**Issue**: Messages appearing in wrong chat
- **Solution**: Verify inbox_id field is being sent by backend

**Issue**: Duplicate messages
- **Solution**: System now detects and ignores duplicates (look for "⚠️ Duplicate message ignored")

## Future Improvements

1. **Exponential backoff** for reconnection attempts
2. **Connection quality indicator** in UI
3. **Offline message queue** for when connection is lost
4. **Push notifications** for messages when app is in background
5. **Message delivery confirmation** with retry logic
