
import 'package:json_annotation/json_annotation.dart';
import 'chat_message.dart';
import 'user.dart';
part 'chat.g.dart';

@JsonSerializable()
class Chat {
  final int? id;
  final String? name;
  final DateTime? createdAt;
  final User? otherUser;
  final ChatMessage? lastMessage;

Chat({
  this.id,
  this.name,
  this.createdAt,
  this.otherUser,
  this.lastMessage
});

factory Chat.fromJson(Map<String,dynamic> json) => _$ChatFromJson(json);

Map<String, dynamic> toJson() => _$ChatToJson(this);

}