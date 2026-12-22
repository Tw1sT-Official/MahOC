import 'package:flutter/services.dart';

class NativeShare {
  static const MethodChannel _channel = MethodChannel('com.tw1st.mah_oc/native');

  static Future<void> shareSelfApk() async {
    await _channel.invokeMethod('shareSelfApk');
  }

  static Future<void> shareText(String text, {String title = 'Share Character Sheet'}) async {
    await _channel.invokeMethod('shareText', {
      'text': text,
      'title': title,
    });
  }
}
