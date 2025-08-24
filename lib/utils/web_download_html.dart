// Web-only implementation for downloading bytes as a file using a Blob
// This file is imported conditionally only on web.
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:convert' show base64Encode;

Future<void> downloadBytes({required String filename, required List<int> bytes, String mimeType = 'application/octet-stream'}) async {
  // Use data URL approach — most robust across browsers and avoids Blob typed array issues
  final u8 = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final b64 = base64Encode(u8);
  final dataUrl = 'data:$mimeType;base64,$b64';
  // Preferred: open via hidden anchor with target _blank; avoids popup blocking in most browsers
  try {
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = dataUrl
      ..target = '_blank'
      ..rel = 'noopener'
      ..style.display = 'none';
    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    return;
  } catch (_) {
    // Fallback: navigate current tab to the PDF
    try {
      html.window.location.href = dataUrl;
      return;
    } catch (__){
      // Final fallback: anchor with download attribute
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = dataUrl
        ..style.display = 'none'
        ..download = 'report.pdf';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
    }
  }
}
