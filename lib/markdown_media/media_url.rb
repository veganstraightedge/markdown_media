require 'uri'

module MarkdownMedia
  # Works out what a URL points to: a site with a player, a media file, or just a page to link to.
  class MediaUrl
    AUDIO = %w[aac m4a mp3 oga ogg wav].freeze
    IMAGE = %w[avif gif jpeg jpg png svg webp].freeze
    VIDEO = %w[3gp avi m3u8 m4v mov mp4 ogv webm].freeze

    SITE_KIND_MAP = {
      'dailymotion.com' =>  :dailymotion,
      'giphy.com'       =>  :giphy,
      'instagram.com'   =>  :instagram,
      'kolektiva.media' =>  :kolektiva,
      'twitter.com'     =>  :twitter,
      'vimeo.com'       =>  :vimeo,
      'youtube.com'     =>  :youtube,
      'youtu.be'        =>  :youtube
    }.freeze

    def initialize(url)
      @url = url
    end

    # sites: :dailymotion, :giphy, :instagram, :kolektiva, :twitter, :vimeo or :youtube
    # files: :audio, :image or :video for a file
    # URLs:  :link for anything else
    def kind
      return site if site_id

      case extension
      when *AUDIO then :audio
      when *IMAGE then :image
      when *VIDEO then :video
      else :link
      end
    end

    # What the site's player needs to find the media.
    # Nil if the URL isn't media on a site with a player, such as someone's profile page.
    def site_id
      case site
      when :dailymotion then path[%r{\A/video/([^/_]+)}, 1]
      when :giphy       then path[%r{\A/(?:gifs|embed)/(?:[^/]*-)?(\w+)/?\z}, 1]
      when :instagram   then @url if path.match?(%r{/(?:p|reel|tv)/[\w-]+})
      when :kolektiva   then path[%r{\A/(?:w|videos/watch|videos/embed)/([\w-]+)}, 1]
      when :twitter     then @url if path.match?(%r{/status/\d+})
      when :vimeo       then path[%r{\A/(\d+)}, 1]
      when :youtube     then youtube_id
      end
    end

    private

    def domain = uri&.host.to_s.downcase.sub(/\A(?:www|m)\./, '')

    def site = SITE_KIND_MAP[domain]

    def youtube_id
      return path[%r{\A/([\w-]+)}, 1] if uri.host.downcase == 'youtu.be'

      path[%r{\A/embed/([\w-]+)}, 1] || uri.query.to_s[/(?:\A|&)v=([\w-]+)/, 1]
    end

    def path = uri.path.to_s

    # Nil for a URL that Ruby can't parse, such as one with accents in it.
    def uri
      URI.parse(@url)
    rescue URI::InvalidURIError
      nil
    end

    # Goes by the text, so that it works for files with accents in their names too.
    def extension = @url[%r{\A[^?\#]*/[^/?\#]*\.(\w+)(?:[?\#]|\z)}, 1].to_s.downcase
  end
end
