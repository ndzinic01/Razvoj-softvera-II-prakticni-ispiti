import 'dart:convert';
import 'package:ecommerce_mobile/models/chat_message.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:http/http.dart' as http show get;


class ChatMessageProvider extends BaseProvider<ChatMessage> {
  ChatMessageProvider() : super("ChatMessages");

  @override
  ChatMessage fromJson(dynamic data) => 
  ChatMessage.fromJson(data as Map<String, dynamic>);

  Future<List<ChatMessage>> getByChat(int chatId) async {
    final uri = Uri.parse('${BaseProvider.baseUrl}ChatMessages/ByChat/$chatId');
    final response = await http.get(uri, headers: createHeaders());

    validateResponse(response);

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((item) => ChatMessage.fromJson(item as Map<String,dynamic>)).toList();
  }

  Future<ChatMessage> sendMessage(int chatId, String message) {
    return insert({
      'chatId': chatId,
      'message': message,
    });
  }

  Future<void> deleteMessage(int messageId) async{
    await remove(messageId);
  }
}