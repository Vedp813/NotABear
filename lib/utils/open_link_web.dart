import 'dart:html' as html;

bool openCompany(String path) {
  try {
    final url = (path.startsWith('http://') || path.startsWith('https://')) ? path : '${html.window.location.origin}$path';
    // Create a temporary anchor and programmatically click it. This
    // behaves like a user-initiated navigation (works better with
    // middle-click / cmd-click and avoids some popup blockers).
    final anchor = html.AnchorElement(href: url)
      ..target = '_blank'
      ..rel = 'noopener noreferrer'
      ..style.display = 'none';
    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    return true;
  } catch (_) {
    return false;
  }
}
