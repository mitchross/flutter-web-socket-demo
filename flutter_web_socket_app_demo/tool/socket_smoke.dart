import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_web_socket_app_demo/chat_socket.dart';
import 'package:flutter_web_socket_app_demo/message.dart';

Future<void> main(List<String> args) async {
  final url = args.isEmpty ? chatUrl : args.single;
  final text = Completer<Message>();
  final photo = Completer<Message>();
  final first = chatSocket(url, photo.complete);
  final second = chatSocket(url, text.complete);
  const timeout = Duration(seconds: 10);
  try {
    await Future.wait(
      [first, second].map((socket) {
        final ready = Completer<void>();
        socket.once('connect', (_) => ready.complete());
        socket.connect();
        return ready.future;
      }),
    ).timeout(timeout);
    sendMessage(first, const Message.text('Hello'));
    if ((await text.future.timeout(timeout)).text != 'Hello') {
      throw StateError('Text did not reach the second client');
    }
    final bytes = await File(
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
    ).readAsBytes();
    sendMessage(second, Message.image(bytes));
    final received = await photo.future.timeout(timeout);
    if (received.toJson()['img'] != base64Encode(bytes)) {
      throw StateError('Photo bytes did not reach the first client');
    }
    print('Both clients received the expected messages.');
  } finally {
    first.dispose();
    second.dispose();
  }
}
