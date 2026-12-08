require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "format_post_body turns blocks into headings, paragraphs, lists and code" do
    html = format_post_body(<<~TEXT)
      Intro paragraph that ends with a period.

      ## Explicit heading

      Short heading line

      - first item
      - second item

      ```ruby
      puts "<hi>"
      ```

      Closing line one,
      closing line two.
    TEXT

    assert_includes html, "<p>Intro paragraph that ends with a period.</p>"
    assert_includes html, "<h2>Explicit heading</h2>"
    assert_includes html, "<h2>Short heading line</h2>"
    assert_includes html, "<ul><li>first item</li><li>second item</li></ul>"
    assert_includes html, "<pre><code>puts &quot;&lt;hi&gt;&quot;</code></pre>"
    assert_includes html, "<p>Closing line one,<br>closing line two.</p>"
  end

  test "format_post_body escapes HTML in content" do
    assert_includes format_post_body("<script>alert(1)</script> is text."), "&lt;script&gt;"
  end
end
