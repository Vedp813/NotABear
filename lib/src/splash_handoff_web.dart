// Web implementation: hide the HTML splash element when the app is ready.
// This file is only imported on web via conditional exports.
import 'dart:html' as html;

void hideSplash() {
  try {
    final splash = html.document.getElementById('splash');
    if (splash != null) {
      splash.style.display = 'none';
    }
  } catch (_) {}
}
