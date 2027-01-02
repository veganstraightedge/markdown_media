require 'cgi'

module MarkdownMedia
  # Turns an embed into HTML. Everything that comes from the embed is escaped.
  class EmbedHtml
    # attributes: extra ones for the outermost tag that isn't just a paragraph, such as id and class
    # caption:    the caption as HTML, for callers that format it. It's used as is, so it must be safe.
    def initialize(embed, attributes: {}, caption: nil, include_media: true)
      @embed         = embed
      @attributes    = attributes.transform_keys(&:to_s)
      @caption       = caption || (escape(embed.caption) if embed.caption)
      @include_media = include_media
    end

    def to_s
      return '' unless @embed.valid?

      case kind
      when :audio   then figure(player_for_file, caption_class: 'caption audio-caption')
      when :image   then figure(image)
      when :link    then link
      when :twitter then figure(player_for_site, caption_class: 'caption')
      when :video
        figure(player_for_file, caption_class: 'caption video-caption', figure_class: 'video-container')
      else
        figure(player_for_site, caption_class: "caption video-caption video-caption-#{kind}", figure_class: 'video-container')
      end
    end

    private

    def kind = @include_media ? @embed.kind : :link

    def figure(media, caption_class: nil, figure_class: nil)
      classes    = [figure_class, @attributes['class']].compact.join(' ')
      attributes = @attributes.merge('class' => (classes unless classes.empty?))
      figcaption = "#{tag('figcaption', 'class' => caption_class)}#{@caption}</figcaption>" if @caption
      lines      = [media, figcaption].compact.map { |line| "  #{line}\n" }

      "#{tag('figure', attributes)}\n#{lines.join}</figure>\n"
    end

    def image
      html = tag('img', 'src' => @embed.url, 'alt' => @embed.alt)
      return html unless @embed.link

      "#{tag('a', 'href' => @embed.link)}#{html}</a>"
    end

    # There's no alt attribute for audio and video, so the alt text goes in a label.
    def player_for_file
      "#{tag(kind, 'controls' => '', 'src' => @embed.url, 'aria-label' => description)}</#{kind}>"
    end

    def player_for_site
      site_id = MediaUrl.new(@embed.url).site_id
      title   = escape(description) if description

      MarkdownMedia.render_erb("players/#{kind}", { embed_id: escape(site_id), title: title }).strip
    end

    def link
      attributes = { 'href' => @embed.url }.merge(@attributes)

      "<p>#{tag('a', attributes)}#{@caption || escape(@embed.url)}</a></p>\n"
    end

    # A player can't be decoration, so empty alt text is no description.
    def description = (@embed.alt unless @embed.alt.to_s.empty?)

    # Leaves out the attributes that are nil.
    def tag(name, attributes)
      attributes_html = attributes.compact.map { |attribute, value| " #{attribute}=\"#{escape(value)}\"" }

      "<#{name}#{attributes_html.join}>"
    end

    def escape(text) = CGI.escapeHTML(text.to_s)
  end
end
