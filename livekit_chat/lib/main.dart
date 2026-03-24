import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NameScreen(),
    );
  }
}

/// ================= NAME SCREEN =================
class NameScreen extends StatefulWidget {
  @override
  _NameScreenState createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  TextEditingController nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0B141A),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Enter Your Name",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
              SizedBox(height: 20),
              TextField(
                controller: nameController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Your name",
                  hintStyle: TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  String name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(name: name),
                      ),
                    );
                  }
                },
                child: Text("Enter Chat"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// ================= CHAT SCREEN =================
class ChatScreen extends StatefulWidget {
  final String name;

  ChatScreen({required this.name});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  Room? room;

  String get myName => widget.name;

  final String livekitUrl = "wss://voice-bot-bidzzhur.livekit.cloud";
  final String tokenUrl = "http://192.168.1.6:8000"; // CHANGE IF NEEDED

  @override
  void initState() {
    super.initState();
    connect();
  }

  Future<void> connect() async {
    room = Room();

    final response = await http.post(
      Uri.parse(tokenUrl),
    );

    final token = response.body;

    await room!.connect(
      livekitUrl,
      token,
    );

    room!.events.listen((event) {
      if (event is DataReceivedEvent) {
        final data =
            jsonDecode(utf8.decode(event.data as Uint8List));

        setState(() {
          messages.add({
            "sender": data["sender"],
            "text": data["text"]
          });
        });
      }
    });
  }

  void sendMessage() {
    if (controller.text.trim().isEmpty) return;

    final msg = controller.text;

    room?.localParticipant?.publishData(
      utf8.encode(jsonEncode({
        "sender": myName,
        "text": msg,
      })),
    );

    setState(() {
      messages.add({
        "sender": myName,
        "text": msg,
      });
    });

    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, color: Colors.white),
            ),
            SizedBox(width: 10),
            Text("Live Chat (${myName})"),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B141A), Color(0xFF1F2C34)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            /// CHAT LIST
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(10),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isMe = msg['sender'] == myName;

                  return Row(
                    mainAxisAlignment: isMe
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        constraints: BoxConstraints(maxWidth: 250),
                        margin: EdgeInsets.symmetric(vertical: 4),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Color(0xFF005C4B)
                              : Color(0xFF202C33),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15),
                            bottomLeft: isMe
                                ? Radius.circular(15)
                                : Radius.circular(0),
                            bottomRight: isMe
                                ? Radius.circular(0)
                                : Radius.circular(15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg['sender']!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              msg['text']!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            /// INPUT BAR
            Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              color: Colors.black,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: Color(0xFF202C33),
                        borderRadius:
                            BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: controller,
                        style:
                            TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Message",
                          hintStyle:
                              TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFF25D366),
                    child: IconButton(
                      icon: Icon(Icons.send,
                          color: Colors.white),
                      onPressed: sendMessage,
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}