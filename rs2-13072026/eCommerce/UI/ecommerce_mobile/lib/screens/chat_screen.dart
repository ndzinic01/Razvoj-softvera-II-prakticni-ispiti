import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/screens/chat_message_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import '../models/chat.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../utils/utils_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late UserProvider _userProvider;
  late ChatProvider _chatProvider;
  
  List<User> users = [];
  List<Chat> chats = [];
  bool isLoadingChats = true;
  bool isLoading = true;
  int? selectedUserId;

  final _formKey = GlobalKey<FormBuilderState>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _userProvider = context.read<UserProvider>();
    _chatProvider = context.read<ChatProvider>();
    _loadUsers();
    _loadChats();
  }

  Future<void> _loadUsers() async {
    try {
      final currentUserId = int.tryParse(AuthProvider.accessTokenDecoded?['Id']
      ?.toString() ?? '');

      final result = await _userProvider.get();

      final otherUsers = (result.items ?? [])
      .where((user) => user.id != currentUserId && user.id != null)
      .toList();

      if(!mounted) return;
      setState(() {
        users = otherUsers;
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

  Future<void> _loadChats() async {
    try {

      final result = await _chatProvider.getChats();
      if(!mounted) return;
      setState(() {

        chats = result;
        isLoadingChats = false;
      });
    } on Exception catch (e) {
      if(!mounted) return;

      setState(() {
        isLoadingChats = false;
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
          
          _buildForm(),
          SizedBox(height: 20,),
          if(isLoading)
            CircularProgressIndicator()
          else if(users.isEmpty)  
            Text("Users are not found.")
          else
             _buildUserDropdown(),

          if(isLoadingChats)
            CircularProgressIndicator()
          else if(chats.isEmpty)  
            Text("Chats are not found.")
          else
             _buildChatList(),
        ],
      ),
    );
  }

  FormBuilder _buildForm() {
    return FormBuilder(
      key: _formKey,
      child: Column(
        children: [
          FormBuilderTextField(
            name: "name",
            decoration: InputDecoration(labelText: "Enter the chat name."),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else {
                return null;
              }
            },
          ), 
        ],
      ),
    );
  }

  Padding _buildUserDropdown() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField(
                  initialValue: selectedUserId,
                  hint: const Text('Select user'),
                  items: users.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.id,
                      child:  Text('${entry.firstName ?? ''} ${entry.lastName ?? ''}'),
                    );
                  }).toList(),
                  onChanged:(value) {
                    setState(() {
                      selectedUserId = value;
                    });
                  },
                ),
              ),
              ElevatedButton(onPressed:() async {
                final isValid = _formKey.currentState?.saveAndValidate() ?? false;

                if(!isValid){
                  return;
                }

                if(selectedUserId == null)
                {
                  alertBox(context, 'Error', 'Select user');
                  return;
                }
                final name = _formKey.currentState!.value['name'] as String;

                try{
                  await _chatProvider.createChat(name.trim(), selectedUserId!);
                  await _loadChats();
                  _formKey.currentState?.reset();
                  if(!mounted) return;
                  alertBox(context, 'Success', 'Chat successfully created');
                } on Exception catch (e) {
                  if(!mounted) return;
                  alertBox(context, 'Error', e.toString());
                }
              }, child: Text('Kreiraj razgovor'))
            ],
          ),
        );
  }

 Widget _buildChatList() {

  final visibleChats = selectedUserId == null ? chats 
  : chats.where((chat) => chat.otherUser?.id == selectedUserId)
  .toList();

  if(visibleChats.isEmpty){
    return const Text("There is no chats.");
  }
  
  return Column(
    children: visibleChats.map((chat) {
      return ListTile(
        onTap: () async {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                        ChatMessageScreen(chatId: chat.id!,),
              ),
          );
          if(!mounted) return;
          await _loadChats();
        },

        title: Text(chat.name ?? ''),
        subtitle: Text(
        '${chat.otherUser?.firstName ?? ''} '
        '${chat.otherUser?.lastName ?? ''}\n'
        '${chat.createdAt?.toString() ?? ''}\n'
        '${chat.lastMessage?.message ?? 'Nema poruka'}'
        ) ,
      );
    }).toList(),
  );
 }
}
