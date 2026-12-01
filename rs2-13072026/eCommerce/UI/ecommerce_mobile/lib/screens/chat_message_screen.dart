import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/chat_message.dart';
import 'package:ecommerce_mobile/providers/chat_message_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/utils_widgets.dart';

class ChatMessageScreen extends StatefulWidget {
 
  final int chatId;

  const ChatMessageScreen({
    super.key,
    required this.chatId 
    });

  @override
  State<ChatMessageScreen> createState() => _ChatMessageScreenState();
}

class _ChatMessageScreenState extends State<ChatMessageScreen> {
  late ChatMessageProvider _chatMessageProvider;
  
  List<ChatMessage> messages = [];
  bool isLoading = true;
  int? currentUserId;

  final TextEditingController _messageController = TextEditingController();
  @override
  void initState() {
    super.initState();

    _chatMessageProvider = context.read<ChatMessageProvider>();
    currentUserId = int.tryParse(AuthProvider.accessTokenDecoded?['Id']
      ?.toString() ?? '');
    
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      
      final result = await _chatMessageProvider.getByChat(widget.chatId);

      if(!mounted) return;

      setState(() {
        messages = result;
        isLoading = false;
      });
    } on Exception catch (e) {
      if(!mounted) return;

      setState(() {
        isLoading = false;
      });

      alertBox(context, 'Error', e.toString());
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Poruke",
      child: Column(
        children: [
          
         Expanded(
       child: isLoading
      ? const Center(child: CircularProgressIndicator())
      : _buildMessageList(),
),
_builMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {

    if(messages.isEmpty){
      return Text("No messages.");
    }

    return ListView.builder(
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isMyMessage = message.userId == currentUserId;

        return Align(
          alignment: isMyMessage ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.all(8),
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message.message ?? ''),
                Text(message.createdAt?.toString() ?? ''),

                if(isMyMessage)
                  IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteMessage(message.id!),
                  )
                
              ],
            ),
          ),
        );
      });
  }

 Future<void> _deleteMessage(int messageId) async {
   try{
    await _chatMessageProvider.deleteMessage(messageId);
    await _loadMessages();
   }on Exception catch (e){
    if(!mounted) return;
    alertBox(context, 'Greška', e.toString());
   }
 }

  Widget _builMessageInput() {
    return Row(children: [
      Expanded(child: TextField(
        controller: _messageController,
        decoration: const InputDecoration(
          hintText: 'Unesite poruku'
        ),
       ),
      ),
      IconButton(
        icon: Icon(Icons.send),
        onPressed: _sendMessage,
        ),
      ],
    );
  }

  Future<void> _sendMessage() async{
    final text = _messageController.text.trim();
    if(text.isEmpty) return;

    try{
      await _chatMessageProvider.sendMessage(widget.chatId, text);
      _messageController.clear();
      await _loadMessages();

    } on Exception catch (e) {

      if(!mounted) return;
      alertBox(context, 'Greška', e.toString());

    }
  }
  @override 
  void dispose(){
    _messageController.dispose();
    super.dispose();
  }
}
