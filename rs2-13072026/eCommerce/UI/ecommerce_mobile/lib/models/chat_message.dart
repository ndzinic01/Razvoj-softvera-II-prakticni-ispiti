import 'package:json_annotation/json_annotation.dart';
part 'chat_message.g.dart';


@JsonSerializable()
class ChatMessage {
  final int? id;
  final String? message;
  final DateTime? createdAt;
  final int? userId;
  final int? chatId;

ChatMessage({
  this.id,
  this.message,
  this.createdAt,
  this.userId,
  this.chatId
});

factory ChatMessage.fromJson(Map<String,dynamic> json) => _$ChatMessageFromJson(json);

Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

}