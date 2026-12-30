import 'package:socket_io_client/socket_io_client.dart' as io;

import 'message.dart';

const chatUrl = String.fromEnvironment(
  'CHAT_URL',
  defaultValue: 'http://127.0.0.1:3000',
);

io.Socket chatSocket(String url, void Function(Message) receive) {
  final socket = io.io(
    url,
    io.OptionBuilder()
        .setTransports(['websocket'])
        .enableForceNew()
        .disableAutoConnect()
        .build(),
  );
  socket.on('receive_message', (data) {
    final message = Message.parse(data);
    if (message != null) receive(message);
  });
  return socket;
}

void sendMessage(io.Socket socket, Message message) {
  socket.emit('send_message', message.toJson());
}
