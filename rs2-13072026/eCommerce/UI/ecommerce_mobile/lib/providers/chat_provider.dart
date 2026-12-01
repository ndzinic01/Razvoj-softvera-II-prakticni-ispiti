import 'dart:convert';

import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:http/http.dart' as http show get;

import '../models/chat.dart';



class ChatProvider extends BaseProvider<Chat> {
  ChatProvider() : super("Chats");

  @override
  Chat fromJson(dynamic data) => 
  Chat.fromJson(data as Map<String, dynamic>);

  Future<List<Chat>> getChats() async {
    final uri = Uri.parse('${BaseProvider.baseUrl}Chats');
    final response = await http.get(uri, headers: createHeaders());

    validateResponse(response);

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((item) => Chat.fromJson(item as Map<String,dynamic>)).toList();
  }

  Future<Chat> createChat(String name, int otherUserId) {
    return insert({
      'name': name,
      'otherUserId': otherUserId,
    });
  }
}