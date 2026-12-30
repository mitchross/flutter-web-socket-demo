import 'dart:convert';
import 'dart:typed_data';

class Message {
  const Message.text(String value) : text = value, image = null;
  const Message.image(Uint8List bytes) : text = null, image = bytes;

  final String? text;
  final Uint8List? image;

  Map<String, String> toJson() => switch (image) {
    final bytes? => {'img': base64Encode(bytes)},
    null => {'message': text!},
  };

  static Message? parse(Object? data) {
    try {
      // Earlier demo clients sent a JSON string instead of a Socket.IO object.
      if (data is String) data = jsonDecode(data);
      return switch (data) {
        {'message': String text} when text.trim().isNotEmpty => Message.text(
          text,
        ),
        {'img': String value} when value.isNotEmpty => Message.image(
          base64Decode(value),
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}
