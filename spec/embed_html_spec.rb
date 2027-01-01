require "spec_helper"

RSpec.describe MarkdownMedia::EmbedHtml do
  def html(source, **options) = MarkdownMedia::Embed.new(source).to_html(**options)

  describe "an image" do
    it "has its caption, link and alt text" do
      expect(html("[[ /photo.jpg The march. (( /may-day )) {{ A banner. }} ]]")).to eq(<<~HTML)
        <figure>
          <a href="/may-day"><img src="/photo.jpg" alt="A banner."></a>
          <figcaption>The march.</figcaption>
        </figure>
      HTML
    end

    it "has an empty alt attribute if the alt text is empty" do
      expect(html("[[ /divider.png {{ }} ]]")).to include('<img src="/divider.png" alt="">')
    end

    it "has no alt attribute if the alt text is missing" do
      expect(html("[[ /photo.jpg ]]")).to include('<img src="/photo.jpg">')
    end
  end

  it "has a label on audio" do
    expect(html("[[ /song.mp3 A song. {{ A choir. }} ]]")).to eq(<<~HTML)
      <figure>
        <audio controls="" src="/song.mp3" aria-label="A choir."></audio>
        <figcaption class="caption audio-caption">A song.</figcaption>
      </figure>
    HTML
  end

  it "has a container around video" do
    expect(html("[[ /march.mp4 ]]")).to eq(<<~HTML)
      <figure class="video-container">
        <video controls="" src="/march.mp4"></video>
      </figure>
    HTML
  end

  describe "a site" do
    {
      "https://www.youtube.com/watch?v=YX40hbAHx3s"            => "https://www.youtube-nocookie.com/embed/YX40hbAHx3s",
      "https://vimeo.com/2696386"                              => "https://player.vimeo.com/video/2696386",
      "http://www.dailymotion.com/video/x5gwr1v_rojava"        => "//www.dailymotion.com/embed/video/x5gwr1v",
      "https://giphy.com/gifs/cat-funny-OrNbkY7oQOrh6"         => "https://giphy.com/embed/OrNbkY7oQOrh6",
      "https://kolektiva.media/w/qYSQJdR4wPGSNFY1CxrZJ4"       => "https://kolektiva.media/videos/embed/qYSQJdR4wPGSNFY1CxrZJ4"
    }.each do |url, player_url|
      it "has a player with a title for #{url}" do
        output = html("[[ #{url} {{ A film. }} ]]")

        expect(output).to include('<figure class="video-container">', '<iframe title="A film."', "src=\"#{player_url}")
      end
    end

    it "has no title without alt text" do
      expect(html("[[ https://vimeo.com/2696386 ]]")).to include('<iframe src=')
    end

    it "has the site's name in the class of its caption" do
      expect(html("[[ https://vimeo.com/2696386 A film. ]]"))
        .to include('<figcaption class="caption video-caption video-caption-vimeo">A film.</figcaption>')
    end

    it "has the post for Twitter" do
      url = "https://twitter.com/veganstraightedge/status/854782420591165440"

      expect(html("[[ #{url} ]]")).to include('<blockquote class="twitter-tweet"', "<a href=\"#{url}\">")
    end

    it "has the post for Instagram" do
      url = "https://www.instagram.com/p/BYp_h3mhU2o/"

      expect(html("[[ #{url} ]]")).to include('<blockquote class="instagram-media"', "<a href=\"#{url}\"")
    end
  end

  describe "a link" do
    it "has the caption as its text" do
      expect(html("[[ https://example.com/article Read it. ]]"))
        .to eq("<p><a href=\"https://example.com/article\">Read it.</a></p>\n")
    end

    it "has the URL as its text without a caption" do
      expect(html("[[ https://example.com/article ]]"))
        .to eq("<p><a href=\"https://example.com/article\">https://example.com/article</a></p>\n")
    end

    it "is what media becomes without include_media" do
      expect(html("[[ https://vimeo.com/2696386 A film. ]]", include_media: false))
        .to eq("<p><a href=\"https://vimeo.com/2696386\">A film.</a></p>\n")
    end
  end

  describe "the options" do
    it "adds attributes to the figure" do
      expect(html("[[ /photo.jpg ]]", attributes: { id: "march", class: "wide" }))
        .to start_with('<figure id="march" class="wide">')
    end

    it "keeps the class that the figure already has" do
      expect(html("[[ /march.mp4 ]]", attributes: { class: "wide" }))
        .to start_with('<figure class="video-container wide">')
    end

    it "uses a caption that's already HTML" do
      expect(html("[[ /photo.jpg **The** march. ]]", caption: "<strong>The</strong> march."))
        .to include("<figcaption><strong>The</strong> march.</figcaption>")
    end
  end

  it "escapes what comes from the embed" do
    output = html('[[ https://example.com/a.jpg?b="c"&d <script> (( /e"f )) {{ "g" }} ]]')

    expect(output).to eq(<<~HTML)
      <figure>
        <a href="/e&quot;f"><img src="https://example.com/a.jpg?b=&quot;c&quot;&amp;d" alt="&quot;g&quot;"></a>
        <figcaption>&lt;script&gt;</figcaption>
      </figure>
    HTML
  end

  it "escapes the title of a player" do
    expect(html('[[ https://vimeo.com/2696386 {{ "g" }} ]]')).to include('title="&quot;g&quot;"')
  end

  it "is empty for something that isn't an embed" do
    expect(html("just words")).to eq("")
  end
end
