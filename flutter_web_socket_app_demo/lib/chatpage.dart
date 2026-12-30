import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import 'chat_socket.dart';
import 'message.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final io.Socket socket;
  final messages = <Message>[];
  final textController = TextEditingController();
  final scrollController = ScrollController();
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    socket = chatSocket(chatUrl, _append);
    socket.onConnect(_connectionChanged);
    socket.onDisconnect(_connectionChanged);
    socket.connect();
  }

  void _connectionChanged(dynamic _) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    socket.dispose();
    textController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _append(Message message) {
    if (!mounted) return;
    setState(() => messages.add(message));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
  }

  void _send(Message message) {
    sendMessage(socket, message);
    _append(message);
  }

  void _sendText() {
    final text = textController.text.trim();
    if (text.isEmpty || !socket.connected) return;
    _send(Message.text(text));
    textController.clear();
  }

  Future<void> _takePhoto() async {
    try {
      final photo = await picker.pickImage(
        source: ImageSource.camera,
        maxHeight: 250,
        maxWidth: 250,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      if (socket.connected) {
        _send(Message.image(bytes));
      } else {
        _showError('Disconnected. Photo was not sent.');
      }
    } catch (error) {
      if (mounted) _showError('Could not send photo: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _bubble(Message message) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 20, left: 20),
        decoration: BoxDecoration(
          color: Colors.deepPurple,
          borderRadius: BorderRadius.circular(20),
        ),
        child: message.image == null
            ? Text(
                message.text!,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              )
            : Image.memory(
                message.image!,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image, color: Colors.white),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (!socket.connected) const Text('Connecting to chat…'),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: messages.length,
                itemBuilder: (_, index) => _bubble(messages[index]),
              ),
            ),
            ElevatedButton(
              onPressed: socket.connected ? _takePhoto : null,
              child: const Text('Image'),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      decoration: const InputDecoration.collapsed(
                        hintText: 'Send a message...',
                      ),
                      onSubmitted: (_) => _sendText(),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: socket.connected ? _sendText : null,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
