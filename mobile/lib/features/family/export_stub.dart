import 'package:flutter/services.dart';
Future<bool> exportReport(String html,String plain) async {
  await Clipboard.setData(ClipboardData(text:plain));
  return false;
}
Future<bool> exportCalendar(String data) async {
  await Clipboard.setData(ClipboardData(text:data));
  return false;
}
