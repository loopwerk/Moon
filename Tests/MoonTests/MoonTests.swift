@testable import Moon
import XCTest

final class MoonTests: XCTestCase {
  var highlighter: Moon!

  override func setUpWithError() throws {
    highlighter = try Moon()
  }

  // MARK: - highlightCodeBlocks() tests

  func testHighlightCodeBlocks_SingleBlock() throws {
    let html = """
    <article>
    <pre><code class="language-python">def test():
        pass</code></pre>
    </article>
    """

    let result = highlighter.highlightCodeBlocks(in: html)

    XCTAssertTrue(result.contains("<span class=\"token"))
    XCTAssertTrue(result.contains("keyword"))
    XCTAssertTrue(result.contains("language-python"))
  }

  func testHighlightCodeBlocks_MultipleBlocks() throws {
    let html = """
    <pre><code class="language-python">x = 1</code></pre>
    <p>Some text</p>
    <pre><code class="language-javascript">const y = 2;</code></pre>
    """

    let result = highlighter.highlightCodeBlocks(in: html)

    XCTAssertTrue(result.contains("language-python"))
    XCTAssertTrue(result.contains("language-javascript"))
    XCTAssertTrue(result.contains("<p>Some text</p>"))
  }

  func testHighlightCodeBlocks_PreservesPreAttributes() throws {
    let html = """
    <pre data-title="example.py"><code class="language-python">x = 1</code></pre>
    """

    let result = highlighter.highlightCodeBlocks(in: html)

    XCTAssertTrue(result.contains("data-title=\"example.py\""))
  }

  func testHighlightCodeBlocks_NoCodeBlocks() throws {
    let html = "<p>Just some text</p>"
    let result = highlighter.highlightCodeBlocks(in: html)

    XCTAssertEqual(result, html)
  }

  func testHighlightCodeBlocks_HTMLEntities() throws {
    let html = """
    <pre><code class="language-python">if x &lt; 10:
        print(&quot;less&quot;)</code></pre>
    """

    let result = highlighter.highlightCodeBlocks(in: html)

    XCTAssertTrue(result.contains("<span class=\"token"))
  }
}
