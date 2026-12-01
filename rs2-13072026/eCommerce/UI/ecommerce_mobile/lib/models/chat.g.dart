// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Chat _$ChatFromJson(Map<String, dynamic> json) => Chat(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  otherUser: json['otherUser'] == null
      ? null
      : User.fromJson(json['otherUser'] as Map<String, dynamic>),
  lastMessage: json['lastMessage'] == null
      ? null
      : ChatMessage.fromJson(json['lastMessage'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ChatToJson(Chat instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'createdAt': instance.createdAt?.toIso8601String(),
  'otherUser': instance.otherUser,
  'lastMessage': instance.lastMessage,
};
