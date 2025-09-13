class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;
  final bool canRetry;
  final String? originalQuery;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    this.canRetry = false,
    this.originalQuery,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'],
      isUser: json['isUser'],
      isError: json['isError'] ?? false,
      canRetry: json['canRetry'] ?? false,
      originalQuery: json['originalQuery'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'isError': isError,
      'canRetry': canRetry,
      'originalQuery': originalQuery,
    };
  }
}
