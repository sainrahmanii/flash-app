import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _collectionPath = 'message';
  void getCollectionMessages() async {
    final message = await FirebaseFirestore.instance
        .collection(_collectionPath)
        .get();
    print(message.docs.first['test']);
  }

  @override
  void initState() {
    getCollectionMessages();
    super.initState();
  }

  final TextEditingController _textController = TextEditingController();

  void _sendMessage() {
    if (FirebaseAuth.instance.currentUser?.email == null) return;
    FirebaseFirestore.instance.collection(_collectionPath).add({
      'sender': FirebaseAuth.instance.currentUser?.email,
      'test': _textController.text,
      'time': DateTime.now(),
    });

    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: Icon(
              Icons.logout_rounded,
              color: Colors.black,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection(_collectionPath)
                    .orderBy('time')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(snapshot.error.toString()),
                    );
                  }

                  return ListView(
                    children: snapshot.data!.docs.map(
                      (doc) {
                        final sender = doc['sender'];
                        final text = doc['test'];
                        final time = doc['time'];
                        final isSender =
                            sender == FirebaseAuth.instance.currentUser?.email;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: isSender
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(sender),
                              Material(
                                elevation: 5,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(isSender ? 10 : 0),
                                  topRight: Radius.circular(isSender ? 0 : 10),
                                  bottomLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                                color: isSender ? Colors.blue : Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Text(
                                    text,
                                    style: TextStyle(
                                      color: isSender
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ).toList(),
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.blue.shade200,
                    width: 2,
                  ),
                ),
              ),
              child: TextField(
                controller: _textController,
                textInputAction: TextInputAction.send,
                maxLines: null,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  hintText: "Type your message here...",
                  suffixIcon: IconButton(
                    onPressed: _sendMessage,
                    icon: Icon(
                      Icons.send_rounded,
                    ),
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: (value) {
                  _sendMessage();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
