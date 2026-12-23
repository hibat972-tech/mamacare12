// Browser-only local exports. Nothing is uploaded.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
Future<bool> exportReport(String content,String plain) async {
  final url=html.Url.createObjectUrlFromBlob(html.Blob([content],'text/html;charset=utf-8'));
  html.window.open(url,'_blank');
  // Allow the browser to finish reading the Blob before releasing it.
  Future<void>.delayed(const Duration(minutes:2),()=>html.Url.revokeObjectUrl(url));
  return true;
}
Future<bool> exportCalendar(String data) async {
  final url=html.Url.createObjectUrlFromBlob(html.Blob([data],'text/calendar;charset=utf-8'));
  final a=html.AnchorElement(href:url)..download='mamacare-reminder.ics';
  a.click();
  Future<void>.delayed(const Duration(seconds:30),()=>html.Url.revokeObjectUrl(url));
  return true;
}
