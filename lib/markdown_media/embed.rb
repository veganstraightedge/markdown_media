require 'markdown_media/embed_html'
require 'markdown_media/media_url'

module MarkdownMedia
  # One embed in the new syntax, alone on its line:
  #
  #   [[ url caption (( link )) {{ alt }} ]]
  #
  # The URL comes first. The other parts are optional, and can be in any order.
  class Embed
    SOURCE = %r{\A\s*\[\[\s*(?<url>(?:https?://|/)\S+?)(?:\s+(?<rest>.*?))?\s*\]\]\s*\z}
    LINK   = %r{\(\(\s*(?<link>(?!javascript:)(?:[a-z][a-z0-9+.-]*://|mailto:|/|\#)\S*?)\s*\)\)(?!\))}i
    ALT    = /\{\{\s*(?<alt>.*?)\s*\}\}/

    def initialize(source)
      @match = source.match(SOURCE)
    end

    # False if the source isn't an embed. Then there are no parts.
    def valid? = !@match.nil?

    def url = @match && @match[:url]

    # What the URL points to, such as :image or :youtube. See MediaUrl for the others.
    def kind
      MediaUrl.new(url).kind if valid?
    end

    def link = rest[LINK, :link]

    # An empty string means that there's nothing to describe. Nil means that it's missing.
    def alt = rest[ALT, :alt]

    # As typed. Whatever formatting it has is up to the caller.
    def caption
      text = rest.sub(LINK, ' ').sub(ALT, ' ').squeeze(' ').strip
      text unless text.empty?
    end

    # The embed with its parts in order, and one space between them.
    def to_s
      return '' unless valid?

      link_part = "(( #{link} ))" if link
      alt_part  = ['{{', alt, '}}'].reject(&:empty?).join(' ') if alt

      ['[[', url, caption, link_part, alt_part, ']]'].compact.join(' ')
    end

    # With include_media: false, all media becomes links. See EmbedHtml for the other options.
    def to_html(attributes: {}, caption: nil, include_media: true)
      EmbedHtml.new(self, attributes: attributes, caption: caption, include_media: include_media).to_s
    end

    private

    def rest = @match ? @match[:rest].to_s : ''
  end
end
