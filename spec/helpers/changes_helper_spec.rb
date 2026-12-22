# frozen_string_literal: true

require "rails_helper"

RSpec.describe ChangesHelper, type: :helper do
  def html_for(before, after)
    helper.diff_to_html(Differ.diff_by_word(after, before))
  end

  it "shows the deleted and inserted words" do
    html = html_for("quality one", "quality two")

    expect(html).to eq('quality <del class="differ">one</del><ins class="differ">two</ins>')
    expect(html).to be_html_safe
  end

  it "escapes the changed values" do
    expect(html_for("package", "<img src=x>")).to eq(
      '<del class="differ">package</del><ins class="differ">&lt;img src=x&gt;</ins>'
    )
    expect(html_for("<img src=x>", "package")).to eq(
      '<del class="differ">&lt;img src=x&gt;</del><ins class="differ">package</ins>'
    )
  end

  it "escapes the unchanged text" do
    expect(html_for("<b>x</b> one", "<b>x</b> two")).to start_with("&lt;b&gt;x&lt;/b&gt; ")
  end

  it "keeps the comparison operators of formulas readable" do
    expect(html_for("if(a < b, 1, 0)", "if(a > b, 1, 0)")).to eq(
      'if(a<del class="differ"> &lt; </del><ins class="differ"> &gt; </ins>b, 1, 0)'
    )
  end
end
