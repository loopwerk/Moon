import Foundation
import JXKit

/// A syntax highlighter that uses Prism.js via JavaScriptCore to highlight code blocks.
public class Moon: @unchecked Sendable {
  private let context: JXContext
  private let lock = NSLock()

  /// Shared instance for convenience (uses default Prism.js bundle, no additional plugins)
  public static let shared: Moon = {
    do {
      return try Moon()
    } catch {
      fatalError("Failed to initialize Moon: \(error)")
    }
  }()

  /// Initialize the syntax highlighter by loading Prism.js into a JavaScript context.
  /// - Parameters:
  ///   - additionalPlugins: Filenames of additional JavaScript plugins to load (e.g., `["prism-svelte.js"]`)
  ///   - bundle: The bundle to load prism.js and plugins from. For apps, resources are found in `Bundle.main` automatically. For CLI tools, pass your module's `Bundle.module`.
  public init(additionalPlugins: [String] = [], bundle: Bundle? = nil) throws {
    context = JXContext()

    // Load Prism.js - check provided bundle first, then fall back to package bundle
    let prismURL = bundle?.url(forResource: "prism", withExtension: "js") ?? Bundle.main.url(forResource: "prism", withExtension: "js") ?? Bundle.module.url(forResource: "prism", withExtension: "js")

    guard let url = prismURL,
          let prismJS = try? String(contentsOf: url, encoding: .utf8)
    else {
      throw MoonError.failedToLoadPrism
    }

    try context.eval(prismJS)

    // Load additional plugins from provided bundle
    for filename in additionalPlugins {
      let name = (filename as NSString).deletingPathExtension
      let ext = (filename as NSString).pathExtension
      guard let pluginURL = bundle?.url(forResource: name, withExtension: ext) ?? Bundle.main.url(forResource: name, withExtension: ext) else {
        throw MoonError.pluginNotFound(filename)
      }
      let pluginJS = try String(contentsOf: pluginURL, encoding: .utf8)
      try context.eval(pluginJS)
    }

    // Add helper function to highlight all code blocks in HTML
    try context.eval("""
        function highlightHTML(html) {
            // Decode HTML entities so Prism can recognize code syntax
            function decodeEntities(str) {
                return str
                    .replace(/&lt;/g, '<')
                    .replace(/&gt;/g, '>')
                    .replace(/&amp;/g, '&')
                    .replace(/&quot;/g, '"')
                    .replace(/&#39;/g, "'")
                    .replace(/&apos;/g, "'")
                    .replace(/&#(\\d+);/g, (m, n) => String.fromCharCode(n))
                    .replace(/&#x([0-9a-fA-F]+);/g, (m, n) => String.fromCharCode(parseInt(n, 16)));
            }

            // Keep Markup: extract real HTML tags, decode, highlight, restore.
            // The placeholders are made of private-use characters only, including the tag index,
            // so no Prism grammar tokenizes them (as words, constants or numbers) and splits them up.
            function highlightWithMarkup(code, grammar, lang) {
                var tags = [];

                // Step 1: Extract real HTML tags BEFORE decoding entities
                // This way <mark> is extracted, but &lt;div&gt; is not (it's still encoded)
                var stripped = code.replace(/<[^>]+>/g, function(tag) {
                    tags.push(tag);
                    return '\\uE000' + String.fromCharCode(0xE100 + tags.length - 1) + '\\uE001';
                });

                // Step 2: Decode entities in the remaining content
                var decoded = decodeEntities(stripped);

                // Step 3: Highlight the decoded code
                var highlighted = Prism.highlight(decoded, grammar, lang);

                // Step 4: Restore the extracted tags
                highlighted = highlighted.replace(/\\uE000([\\uE100-\\uF8FF])\\uE001/g, function(match, index) {
                    return tags[index.charCodeAt(0) - 0xE100];
                });

                return highlighted;
            }

            // Find and highlight code blocks
            return html.replace(
                /<code\\s+class="language-([^"]+)"[^>]*>([\\s\\S]*?)<\\/code>/g,
                function(match, lang, code) {
                    var grammar = Prism.languages[lang];
                    if (grammar) {
                        var highlighted = highlightWithMarkup(code, grammar, lang);
                        return '<code class="language-' + lang + '">' + highlighted + '</code>';
                    }
                    return match; // Return unchanged if language not found
                }
            );
        }
    """)
  }

  /// Process an HTML string, finding all code blocks and applying syntax highlighting.
  /// This method is thread-safe and can be called from multiple threads concurrently.
  public func highlightCodeBlocks(in html: String) -> String {
    lock.lock()
    defer { lock.unlock() }
    do {
      try context.global.setProperty("__html__", html)
      let result = try context.eval("highlightHTML(__html__)")
      return try result.string
    } catch {
      return html
    }
  }
}

// MARK: - Errors

public enum MoonError: Error {
  case failedToLoadPrism
  case pluginNotFound(String)
}
