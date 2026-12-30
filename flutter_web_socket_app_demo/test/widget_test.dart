import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_socket_app_demo/image_picker.dart' as picker;
import 'package:flutter_web_socket_app_demo/main.dart';
import 'package:flutter_web_socket_app_demo/message.dart';

void main() {
  test('text and photo bytes survive the Socket.IO payload format', () {
    const text = Message.text('Hello 🌎');
    final image = Message.image(Uint8List.fromList([0, 128, 255]));
    expect(Message.parse(text.toJson())?.text, text.text);
    expect(Message.parse(image.toJson())?.image, image.image);
    expect(Message.parse('{"message":"hello"}')?.text, 'hello');
  });

  test('ignores malformed peer data and empty messages', () {
    for (final value in [
      null,
      'invalid',
      {'img': '!'},
      {'message': ' '},
      {'img': 3},
    ]) {
      expect(Message.parse(value), isNull);
    }
  });

  testWidgets('chat waits for the server before sending', (tester) async {
    await tester.pumpWidget(const DemoApp());
    expect(find.text('Connecting to chat…'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('picker validates image options and lets the user cancel', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await tester.pumpWidget(const picker.MyApp());
      expect(find.byTooltip('Take a Video'), findsOneWidget);
      await tester.tap(find.byTooltip('Pick Image from gallery'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, '101');
      await tester.tap(find.text('PICK'));
      await tester.pumpAndSettle();
      expect(find.text('Enter 0 to 100'), findsOneWidget);
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(find.text('You have not yet picked an image.'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
