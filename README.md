# Flutter Socket.IO demo

Two clients exchange text and camera photos through a Node.js relay. A separate demo previews photos and videos from the camera or gallery.

<img src="webrtc_flutter.png" height="500px" alt="Two chat clients exchanging messages">

The original chat example was inspired by [Realtime chat with Flutter, Node.js and Socket.IO](https://medium.com/flutter-community/realtime-chat-app-flutter-node-js-socket-io-e298cd27fb06).

## Run the chat

Use Flutter 3.50.4 with Dart 3.14.4 and Node.js 26. The mobile apps target Android API 24 or newer and iOS 15 or newer.

1. Start the relay from the repository root.

   ```sh
   cd nodejs-ws
   npm ci
   node index.js
   ```

2. Open a second terminal. Check the relay with two Dart clients.

   ```sh
   cd flutter_web_socket_app_demo
   flutter pub get
   dart run tool/socket_smoke.dart
   ```

3. Run the chat on each device. Use an iOS simulator or forward the Android device port with `adb reverse tcp:3000 tcp:3000`.

   ```sh
   flutter run
   ```

The relay listens on loopback by default. For another port, set `PORT` and pass the URL to the smoke test as its first argument.
For a trusted LAN, start the relay with `HOST=<computer-lan-ip> node index.js`.
Run the client with `flutter run --dart-define=CHAT_URL=http://<computer-lan-ip>:3000`.
The demo broadcasts to every other connected client without authentication. Keep it off public networks. Use HTTPS for Android release builds.

## Preview photos and videos

Run `flutter run -t lib/image_picker.dart` from the Flutter directory. The picker works without the relay.
Use a physical device for camera capture.

## Verify changes

Run `flutter analyze` and `flutter test` from the Flutter directory. Run the socket check above with the relay active.
