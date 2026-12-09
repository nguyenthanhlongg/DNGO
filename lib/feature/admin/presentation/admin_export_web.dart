// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:convert';
import 'dart:html' as html;

bool download(String name, String contents) {
  final url = html.Url.createObjectUrlFromBlob(
    html.Blob([utf8.encode(contents)], 'text/csv;charset=utf-8'),
  );
  final anchor = html.AnchorElement(href: url)..download = name;
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  Future<void>.delayed(
    const Duration(seconds: 2),
    () => html.Url.revokeObjectUrl(url),
  );
  return true;
}

bool printReceipt(String title, List<List<String>> rows) {
  const escape = HtmlEscape();
  final heading = escape.convert(title);
  final body = rows
      .map(
        (row) =>
            '<tr><th>${escape.convert(row[0])}</th><td>${escape.convert(row[1])}</td></tr>',
      )
      .join();
  final markup =
      '''
<!doctype html><html lang="vi"><meta charset="utf-8"><title>$heading</title>
<style>
body{font:16px system-ui;margin:36px} table{border-collapse:collapse;width:100%}
th,td{text-align:left;padding:12px;border-bottom:1px solid #ddd} h1{color:#2d7933}
</style>
<h1>$heading</h1><table>$body</table>
<script>addEventListener('load', () => print());</script></html>
''';
  final url = html.Url.createObjectUrlFromBlob(
    html.Blob([utf8.encode(markup)], 'text/html;charset=utf-8'),
  );
  html.window.open(url, '_blank', 'noopener');
  Future<void>.delayed(
    const Duration(minutes: 1),
    () => html.Url.revokeObjectUrl(url),
  );
  return true;
}
