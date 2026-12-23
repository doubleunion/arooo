require "spec_helper"

describe ApplicationHelper do
  describe "markdown" do
    it "should leave regular text alone" do
      text = "This is regular text with no line breaks or markdown"
      expect(markdown(text)).to eq("<p>#{text}</p>\n")
    end

    it "should replace line breaks (Windows and *nix) with HTML breaks" do
      unix_input_text = "This is some text with\na *nix line break"
      unix_output_text = "This is some text with<br>\na *nix line break"
      expect(markdown(unix_input_text)).to eq("<p>#{unix_output_text}</p>\n")

      windows_input_text = "This is some text with\r\na Windows line break"
      windows_output_text = "This is some text with<br>\na Windows line break"
      expect(markdown(windows_input_text)).to eq("<p>#{windows_output_text}</p>\n")
    end

    it "should interpret <h#>" do
      h1_underline_input_text = "h1\n==\nbody"
      h1_underline_output_text = "<h1>h1</h1>\n\n<p>body</p>\n"
      expect(markdown(h1_underline_input_text)).to eq(h1_underline_output_text)

      h1_hash_input_text = "# h1\nbody"
      h1_hash_output_text = "<h1>h1</h1>\n\n<p>body</p>\n"
      expect(markdown(h1_hash_input_text)).to eq(h1_hash_output_text)
    end

    it "should interpret code" do
      code_block_input_text = "    code1\n    code2"
      code_block_output_text = "<pre><code class=\"prettyprint\">code1\ncode2\n</code></pre>\n"
      expect(markdown(code_block_input_text)).to eq(code_block_output_text)

      code_inline_input_text = "````code1\ncode2````"
      code_inline_output_text = "<pre><code class=\"prettyprint lang-code1\">code2````\n</code></pre>\n"
      expect(markdown(code_inline_input_text)).to eq(code_inline_output_text)
    end
  end

  # Text from applicants and members is untrusted: it must never become live
  # HTML or a script link in another user's browser.
  describe "untrusted input" do
    def fragment(html)
      Nokogiri::HTML.fragment(html.to_s)
    end

    def expect_harmless(html)
      doc = fragment(html)
      expect(doc.css("script, iframe, object, embed, form, style, svg")).to be_empty
      doc.css("*").each do |node|
        expect(node.attribute_nodes.map(&:name).grep(/\Aon/i)).to be_empty
        %w[href src].each do |name|
          expect(node[name].to_s.strip).not_to match(/\A(javascript|data|vbscript):/i)
        end
      end
    end

    attacks = [
      "<img src=x onerror=alert(1)>",
      "<script>alert(1)</script>",
      "[x](javascript:alert(2))",
      "[x](JaVaScRiPt:alert(2))",
      "![x](javascript:alert(2))",
      "[x](data:text/html;base64,PHNjcmlwdD4=)",
      "<javascript:alert(2)>",
      "<a href=\"javascript:alert(2)\">x</a>",
      "[x][1]\n\n[1]: javascript:alert(2)",
      "[x](http://example.com \"\\\" onmouseover=alert(1)\")",
      "```\"><script>alert(1)</script>\ncode\n```",
      "\"<img src=x onerror=alert(1)>\""
    ]

    attacks.each do |attack|
      it "markdown neutralizes #{attack.inspect}" do
        expect_harmless(markdown(attack))
      end

      it "external_auto_link neutralizes #{attack.inspect}" do
        expect_harmless(ApplicationController.helpers.external_auto_link(attack))
      end
    end

    it "shows raw HTML as text" do
      expect(fragment(markdown("<b>hi</b>")).text.strip).to eq("<b>hi</b>")
    end

    it "keeps ordinary links" do
      link = fragment(markdown("[DU](https://doubleunion.org)")).at_css("a")
      expect(link["href"]).to eq("https://doubleunion.org")
      auto = fragment(ApplicationController.helpers.external_auto_link("https://example.com")).at_css("a")
      expect(auto["href"]).to eq("https://example.com")
    end
  end
end
