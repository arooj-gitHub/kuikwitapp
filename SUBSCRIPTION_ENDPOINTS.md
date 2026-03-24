# Chat Subscription Endpoints Reference

## Overview
This document lists all the GraphQL subscriptions used in the Kuikwit chat system.

## WebSocket Endpoint
```
wss://app.kuikwit.com:8081/subscriptions
```

## Available Subscriptions

### 1. chatDetailAdded
**Purpose**: Receives new messages in any chat conversation

**Subscription Query**:
```graphql
subscription chatdetailadded {
  chatdetailadded {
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
```

**Response Example**:
```json
{
  "data": {
    "chatdetailadded": {
      "inbox_id": "120267",
      "customerId": "26342199222084181",
      "pageId": "977475258788174",
      "messageId": "m_abc123",
      "messagetext": "Hello!",
      "messagetimestamp": "1770809769000",
      "messagetype": "incoming",
      "agentId": "203",
      "file": null,
      "mediatype": null
    }
  }
}
```

### 2. inboxDetailAdded
**Purpose**: Receives notifications when a new chat conversation is created

**Subscription Query**:
```graphql
subscription InboxDetailAdded {
  inboxdetailadded {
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
  }
}
```

**Response Example**:
```json
{
  "data": {
    "inboxdetailadded": {
      "messagetimestamp": "1770809769000",
      "agentId": "203",
      "customerName": "John Doe",
      "customerPicture": "https://example.com/pic.jpg",
      "messagetext": "Hi there!",
      "customerId": "12345",
      "pageId": "67890",
      "messageId": "m_xyz789",
      "read": 0,
      "pageName": "My Page",
      "accesstoken": "token123",
      "labels": null
    }
  }
}
```

### 3. inboxDetailChanged
**Purpose**: Receives updates when an existing chat conversation is modified

**Subscription Query**:
```graphql
subscription inboxdetailchanged {
  inboxdetailchanged {
    messagetimestamp
    messagetext
    customerId
    pageId
    read
  }
}
```

**Response Example**:
```json
{
  "data": {
    "inboxdetailchanged": {
      "messagetimestamp": "1770809769000",
      "messagetext": "Updated message",
      "customerId": "12345",
      "pageId": "67890",
      "read": 1
    }
  }
}
```

### 4. deliveryStatusChanged
**Purpose**: Receives notifications when a message delivery status changes

**Subscription Query**:
```graphql
subscription DeliveryStatusChanged {
  deliverystatuschanged {
    inboxId
    deliverytimestamp
    messageId
  }
}
```

**Response Example**:
```json
{
  "data": {
    "deliverystatuschanged": {
      "inboxId": "120267",
      "deliverytimestamp": "1770809770000",
      "messageId": "m_abc123"
    }
  }
}
```

### 5. receiptReadStatusChanged
**Purpose**: Receives notifications when a message is read

**Subscription Query**:
```graphql
subscription ReceiptReadStatusChanged {
  receiptreadstatuschanged {
    inboxId
    receiptreadtimestamp
  }
}
```

**Response Example**:
```json
{
  "data": {
    "receiptreadstatuschanged": {
      "inboxId": "120267",
      "receiptreadtimestamp": "1770809771000"
    }
  }
}
```

## Connection Flow

### 1. Initial Connection
```json
{
  "type": "connection_init",
  "payload": {
    "userId": "203",
    "mainSuperAdminId": 203
  }
}
```

### 2. Connection Acknowledgment
```json
{
  "type": "connection_ack"
}
```

### 3. Start Subscription
```json
{
  "type": "start",
  "id": "chat-detail-added-1234567890",
  "payload": {
    "query": "subscription { chatdetailadded { ... } }",
    "variables": {}
  }
}
```

### 4. Receive Data
```json
{
  "type": "next",
  "id": "chat-detail-added-1234567890",
  "payload": {
    "data": {
      "chatdetailadded": { ... }
    }
  }
}
```

## Query Endpoints

### lastChatBySourceWithPagination
**Purpose**: Fetches the list of chats with pagination

**Endpoint**: `https://app.kuikwit.com:8081/graphql`

**Query**:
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
      marknottoaddinchatcircle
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

**Variables**:
```json
{
  "source": "all",
  "agentId": "203",
  "limit": 10,
  "cursor": "",
  "query": "",
  "filter": ""
}
```

**Response**:
```json
{
  "data": {
    "lastChatBySourceWithPagination": {
      "chatDetails": [
        {
          "id": "120267",
          "messageId": null,
          "source": "facebook",
          "messagetext": "hoooi",
          "messagetimestamp": "1770809769000",
          "customerName": "Arooj Akbar Ali",
          "customerPicture": "https://...",
          "read": 1,
          "labels": null,
          "marknottoaddinchatcircle": null,
          "chatorder": "1770809770000",
          "salesDone": null,
          "customerId": "26342199222084181",
          "pageId": "977475258788174",
          "pageName": "aroojpage",
          "accesstoken": "EAAEZB2...",
          "agentId": "203"
        }
      ],
      "nextCursor": null,
      "hasNextPage": false,
      "dataCounts": 1
    }
  }
}
```

### completeChatByInboxId
**Purpose**: Fetches all messages for a specific chat conversation

**Query**:
```graphql
query completeChatByInboxId(
  $inboxId: ID!
  $markChatRead: Boolean!
  $source: String!
) {
  completeChatByInboxId(
    inboxId: $inboxId
    markChatRead: $markChatRead
    source: $source
  ) {
    source
    chats {
      id
      number
      whatsappNumberId
      replyId
      messageId
      messagetext
      messagetimestamp
      messagetype
      agentId
      deliverytimestamp
      receiptreadtimestamp
      file
      mediatype
      inbox_id
      success
    }
  }
}
```

**Variables**:
```json
{
  "inboxId": "120267",
  "markChatRead": false,
  "source": "facebook"
}
```

## Authentication

All requests require authentication via cookies:
- `access-token`: JWT access token
- `refresh-token`: JWT refresh token

These are automatically added by the `CookieHttpClient` in `main.dart`.

## Error Handling

### Common Errors

**Connection Failed**:
```json
{
  "type": "error",
  "payload": {
    "message": "Connection failed"
  }
}
```

**Subscription Error**:
```json
{
  "type": "error",
  "id": "chat-detail-added-1234567890",
  "payload": {
    "message": "Subscription error"
  }
}
```

## Testing with GraphQL Playground

You can test these subscriptions using a GraphQL client:

1. **Connect to WebSocket**:
   ```
   wss://app.kuikwit.com:8081/subscriptions
   ```

2. **Send connection_init**:
   ```json
   {
     "type": "connection_init",
     "payload": {
       "userId": "YOUR_USER_ID",
       "mainSuperAdminId": YOUR_ADMIN_ID
     }
   }
   ```

3. **Start subscription**:
   ```json
   {
     "type": "start",
     "id": "1",
     "payload": {
       "query": "subscription { chatdetailadded { inbox_id messagetext } }"
     }
   }
   ```

4. **Wait for messages**:
   Messages will arrive with `type: "next"`

## Notes

- All timestamps are in milliseconds since epoch
- The `inbox_id` field is crucial for matching messages to chats
- Subscriptions automatically reconnect if disconnected
- Multiple subscriptions can be active simultaneously
- Each subscription has a unique ID for tracking
