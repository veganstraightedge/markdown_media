require 'spec_helper'

RSpec.describe MarkdownMedia::MediaUrl do
  {
    'https://www.youtube.com/watch?v=YX40hbAHx3s'                     => [:youtube,     'YX40hbAHx3s'],
    'https://www.youtube.com/watch?t=10&v=YX40hbAHx3s'                => [:youtube,     'YX40hbAHx3s'],
    'https://m.youtube.com/watch?v=YX40hbAHx3s'                       => [:youtube,     'YX40hbAHx3s'],
    'https://www.youtube.com/embed/YX40hbAHx3s'                       => [:youtube,     'YX40hbAHx3s'],
    'https://youtu.be/YX40hbAHx3s?t=10'                               => [:youtube,     'YX40hbAHx3s'],
    'https://vimeo.com/2696386'                                       => [:vimeo,       '2696386'],
    'http://www.dailymotion.com/video/x5gwr1v_anarchists-in-rojava'   => [:dailymotion, 'x5gwr1v'],
    'https://giphy.com/gifs/cat-funny-OrNbkY7oQOrh6'                  => [:giphy,       'OrNbkY7oQOrh6'],
    'https://kolektiva.media/w/qYSQJdR4wPGSNFY1CxrZJ4'                => [:kolektiva,   'qYSQJdR4wPGSNFY1CxrZJ4'],
    'https://www.instagram.com/p/BYp_h3mhU2o/'                        => [:instagram,   'https://www.instagram.com/p/BYp_h3mhU2o/'],
    'https://twitter.com/veganstraightedge/status/854782420591165440' => [:twitter,     'https://twitter.com/veganstraightedge/status/854782420591165440'],
    'https://example.com/song.mp3'                                    => [:audio, nil],
    'https://example.com/march.mp4'                                   => [:video, nil],
    'https://example.com/PHOTO.JPG?size=2'                            => [:image, nil],
    'https://example.com/photo.webp'                                  => [:image, nil],
    '/uploads/manifestación.png'                                      => [:image, nil],
    'https://example.com/article'                                     => [:link,  nil]
  }.each do |url, (kind, site_id)|
    it "recognizes #{url} as #{kind}" do
      media_url = described_class.new url

      expect(media_url.kind).to    eq kind
      expect(media_url.site_id).to eq site_id
    end
  end

  # Pages on those sites that aren't media, and sites that only look like them
  %w[
    https://www.youtube.com
    https://www.youtube.com/@crimethinc
    https://vimeo.com/channels/staffpicks
    https://giphy.com/search/cats
    https://kolektiva.media/a/crimethinc
    https://twitter.com/crimethinc
    https://www.instagram.com/crimethinc
    https://notyoutube.com/watch?v=YX40hbAHx3s
  ].each do |url|
    it "recognizes #{url} as a link" do
      expect(described_class.new(url).kind).to eq :link
    end
  end
end
