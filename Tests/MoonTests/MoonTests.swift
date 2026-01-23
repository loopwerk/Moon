@testable import Moon
import XCTest

final class MoonTests: XCTestCase {
  var moon: Moon!

  override func setUpWithError() throws {
    moon = try Moon()
  }

  func testHighlightCodeBlocks_Python() throws {
    let html = #"<code class="language-python">x = 1</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-python">x <span class="token operator">=</span> <span class="token number">1</span></code>"#
    XCTAssertEqual(result, expected)
  }

  func testHighlightCodeBlocks_JavaScript() throws {
    let html = #"<code class="language-javascript">const x = 1;</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-javascript"><span class="token keyword">const</span> x <span class="token operator">=</span> <span class="token number">1</span><span class="token punctuation">;</span></code>"#
    XCTAssertEqual(result, expected)
  }

  func testHighlightCodeBlocks_PreservesPreAttributes() throws {
    let html = #"<pre data-title="example.py"><code class="language-python">x = 1</code></pre>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<pre data-title="example.py"><code class="language-python">x <span class="token operator">=</span> <span class="token number">1</span></code></pre>"#
    XCTAssertEqual(result, expected)
  }

  func testHighlightCodeBlocks_NoCodeBlocks() throws {
    let html = "<p>Just some text</p>"
    let result = moon.highlightCodeBlocks(in: html)
    XCTAssertEqual(result, html)
  }

  func testHighlightCodeBlocks_HTMLEntities() throws {
    let html = #"<code class="language-python">x &lt; 1</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-python">x <span class="token operator">&lt;</span> <span class="token number">1</span></code>"#
    XCTAssertEqual(result, expected)
  }

  func testHighlightCodeBlocks_UnknownLanguage() throws {
    let html = #"<code class="language-notreal">foo bar</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    XCTAssertEqual(result, html)
  }

  func testHighlightCodeBlocks_ShellSession() throws {
    let html = #"<code class="language-shell-session">$ echo hello</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-shell-session"><span class="token command"><span class="token shell-symbol important">$</span> <span class="token bash language-bash"><span class="token builtin class-name">echo</span> hello</span></span></code>"#
    XCTAssertEqual(result, expected)
  }
  
  func testHighlightCodeBlocks_Po() throws {
    let html = #"<code class="language-po">msgid "hello"</code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-po"><span class="token keyword">msgid</span> <span class="token string">"hello"</span></code>"#
    XCTAssertEqual(result, expected)
  }
  
  // MARK: - Keep Markup tests

  func testHighlightCodeBlocks_PreservesMarkTags() throws {
    let html = #"<code class="language-python"><mark>x = 1</mark></code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-python"><mark>x <span class="token operator">=</span> <span class="token number">1</span></mark></code>"#
    XCTAssertEqual(result, expected)
  }

  func testHighlightCodeBlocks_PreservesMultipleMarkTags() throws {
    let html = #"<code class="language-python"><mark>x</mark> = <mark>1</mark></code>"#
    let result = moon.highlightCodeBlocks(in: html)
    let expected = #"<code class="language-python"><mark>x</mark> <span class="token operator">=</span> <mark><span class="token number">1</span></mark></code>"#
    XCTAssertEqual(result, expected)
  }
}
