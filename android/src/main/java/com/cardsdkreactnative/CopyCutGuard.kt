package com.cardsdkreactnative

import android.webkit.WebView

/**
 * Stops the payer from copying or cutting text out of the card form's fields.
 *
 * The fields live in an iframe of the card page, served from the same site, so a script in the
 * page can reach them. The script cancels the `copy` and `cut` events in every document of the
 * page, which is what the text selection menu's Copy and Cut and the keyboard shortcuts fire. It
 * checks four times a second and covers a document again when the iframe reloads, for example on
 * a theme change. Pasting is left alone. Running it again is harmless. It is card_flutter's
 * script, plus a flag so that [allow] can turn it off in a page it already covers.
 */
internal object CopyCutGuard {
  private const val SCRIPT =
    "(function () {" +
      "  window.__tapCopyCutOff = false;" +
      "  if (window.__tapCopyCutGuard) return;" +
      "  window.__tapCopyCutGuard = true;" +
      "  function block(e) { if (window.__tapCopyCutOff) return; e.preventDefault(); e.stopImmediatePropagation(); }" +
      "  function guard(doc, depth) {" +
      "    if (!doc || depth > 3) return;" +
      "    if (!doc.__tapCopyCutGuard) {" +
      "      doc.__tapCopyCutGuard = true;" +
      "      doc.addEventListener('copy', block, true);" +
      "      doc.addEventListener('cut', block, true);" +
      "    }" +
      "    var frames = doc.getElementsByTagName('iframe');" +
      "    for (var i = 0; i < frames.length; i++) {" +
      "      try { guard(frames[i].contentDocument, depth + 1); } catch (e) { /* another site's frame */ }" +
      "    }" +
      "  }" +
      "  function sync() { guard(document, 0); }" +
      "  sync();" +
      "  setInterval(sync, 250);" +
      "})();"

  private const val ALLOW = "window.__tapCopyCutOff = true;"

  /** Blocks copy and cut in the page the web view shows. Call it on the main thread. */
  fun apply(webView: WebView?) {
    webView?.evaluateJavascript(SCRIPT, null)
  }

  /** Lets copy and cut work again in a page that [apply] covered. Call it on the main thread. */
  fun allow(webView: WebView?) {
    webView?.evaluateJavascript(ALLOW, null)
  }
}
