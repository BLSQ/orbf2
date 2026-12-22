# frozen_string_literal: true

module ChangesHelper
  TAGS = {
    "\u0001" => '<del class="differ">', "\u0002" => "</del>",
    "\u0003" => '<ins class="differ">', "\u0004" => "</ins>"
  }.freeze

  module MarkedFormat
    def self.format(change)
      deleted = "\u0001#{change.delete}\u0002" unless change.delete.empty?
      inserted = "\u0003#{change.insert}\u0004" unless change.insert.empty?
      "#{deleted}#{inserted}"
    end
  end

  # differ doesn't escape the values: mark the changes, escape the whole text, then turn the marks into tags
  # (escaping before the diff would split the entities)
  def diff_to_html(diff)
    ERB::Util.html_escape(diff.format_as(MarkedFormat)).to_str.gsub(/[\u0001-\u0004]/, TAGS).html_safe
  end
end
