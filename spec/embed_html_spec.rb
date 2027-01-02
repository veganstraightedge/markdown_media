require 'spec_helper'

RSpec.describe MarkdownMedia::EmbedHtml do
  def html(source, **options)
    MarkdownMedia::Embed.new(source).to_html(**options)
  end

  describe 'an image' do
    it 'has its caption, link and alt text' do
      input = '[[ /photo.jpg The march. (( /may-day )) {{ A banner. }} ]]'
      rendered_output = html input

      expected_output = <<~HTML
        <figure>
          <a href="/may-day"><img src="/photo.jpg" alt="A banner."></a>
          <figcaption>The march.</figcaption>
        </figure>
      HTML

      expect(rendered_output).to eq expected_output
    end

    it 'has an empty alt attribute if the alt text is empty' do
      input = '[[ /divider.png {{ }} ]]'
      rendered_output = html input
      expected_output = '<img src="/divider.png" alt="">'

      expect(rendered_output).to include expected_output
    end

    it 'has no alt attribute if the alt text is missing' do
      input = '[[ /photo.jpg ]]'
      rendered_output = html input
      expected_output = '<img src="/photo.jpg">'

      expect(rendered_output).to include expected_output
    end
  end

  it 'has a label on audio' do
    input = '[[ /song.mp3 A song. {{ A choir. }} ]]'
    rendered_output = html input

    expected_output = <<~HTML
      <figure>
        <audio controls="" src="/song.mp3" aria-label="A choir."></audio>
        <figcaption class="caption audio-caption">A song.</figcaption>
      </figure>
    HTML

    expect(rendered_output).to eq expected_output
  end

  it 'has a container around video' do
    input = '[[ /march.mp4 ]]'
    rendered_output = html input

    expected_output = <<~HTML
      <figure class="video-container">
        <video controls="" src="/march.mp4"></video>
      </figure>
    HTML

    expect(rendered_output).to eq expected_output
  end

  describe 'a site' do
    {
      'https://www.youtube.com/watch?v=YX40hbAHx3s'      => 'https://www.youtube-nocookie.com/embed/YX40hbAHx3s',
      'https://vimeo.com/2696386'                        => 'https://player.vimeo.com/video/2696386',
      'http://www.dailymotion.com/video/x5gwr1v_rojava'  => '//www.dailymotion.com/embed/video/x5gwr1v',
      'https://giphy.com/gifs/cat-funny-OrNbkY7oQOrh6'   => 'https://giphy.com/embed/OrNbkY7oQOrh6',
      'https://kolektiva.media/w/qYSQJdR4wPGSNFY1CxrZJ4' => 'https://kolektiva.media/videos/embed/qYSQJdR4wPGSNFY1CxrZJ4'
    }.each do |url, player_url|
      it "has a player with a title for #{url}" do
        output = html("[[ #{url} {{ A film. }} ]]")

        expect(output).to include '<figure class="video-container">'
        expect(output).to include '<iframe title="A film."'
        expect(output).to include "src=\"#{player_url}"
      end
    end

    it 'has no title without alt text' do
      input = '[[ https://vimeo.com/2696386 ]]'
      rendered_output = html input
      expected_output = '<iframe src='

      expect(rendered_output).to include expected_output
    end

    it 'has the site’s name in the class of its caption' do
      input = '[[ https://vimeo.com/2696386 A film. ]]'
      rendered_output = html input
      expected_output = '<figcaption class="caption video-caption video-caption-vimeo">A film.</figcaption>'

      expect(rendered_output).to include expected_output
    end

    it 'has the post for Twitter' do
      input = '[[ https://twitter.com/veganstraightedge/status/854782420591165440 ]]'
      rendered_output = html input

      expected_output_fragments = [
        '<blockquote class="twitter-tweet"',
        '<a href="https://twitter.com/veganstraightedge/status/854782420591165440">'
      ]

      expect(rendered_output).to include expected_output_fragments.first
      expect(rendered_output).to include expected_output_fragments.last
    end

    it 'has the post for Instagram' do
      input = '[[ https://www.instagram.com/p/BYp_h3mhU2o/ ]]'
      rendered_output = html input
      expected_output_fragments = [
        '<blockquote class="instagram-media"',
        '<a href="https://www.instagram.com/p/BYp_h3mhU2o/'
      ]

      expect(rendered_output).to include expected_output_fragments.first
      expect(rendered_output).to include expected_output_fragments.last
    end
  end

  describe 'a link' do
    it 'has the caption as its text' do
      input = '[[ https://example.com/article Read it. ]]'
      rendered_output = html input
      expected_output = <<~HTML
        <p><a href="https://example.com/article">Read it.</a></p>
      HTML

      expect(rendered_output).to eq expected_output
    end

    it 'has the URL as its text without a caption' do
      input = '[[ https://example.com/article ]]'
      rendered_output = html input
      expected_output = <<~HTML
        <p><a href="https://example.com/article">https://example.com/article</a></p>
      HTML

      expect(rendered_output).to eq expected_output
    end

    it 'is what media becomes without include_media' do
      input = '[[ https://vimeo.com/2696386 A film. ]]'
      rendered_output = html input, include_media: false
      expected_output = <<~HTML
        <p><a href="https://vimeo.com/2696386">A film.</a></p>
      HTML

      expect(rendered_output).to eq expected_output
    end
  end

  describe 'the options' do
    it 'adds attributes to the figure' do
      input = '[[ /photo.jpg ]]'
      rendered_output = html input, attributes: { id: 'march', class: 'wide' }
      expected_output = '<figure id="march" class="wide">'

      expect(rendered_output).to start_with expected_output
    end

    it 'keeps the class that the figure already has' do
      input = '[[ /march.mp4 ]]'
      rendered_output = html input, attributes: { class: 'wide' }
      expected_output = '<figure class="video-container wide">'

      expect(rendered_output).to start_with expected_output
    end

    it 'uses a caption that’s already HTML' do
      input = '[[ /photo.jpg **The** march. ]]'
      rendered_output = html input, caption: '<strong>The</strong> march.'
      expected_output = '<figcaption><strong>The</strong> march.</figcaption>'

      expect(rendered_output).to include expected_output
    end
  end

  it 'escapes what comes from the embed' do
    input = '[[ https://example.com/a.jpg?b="c"&d <script> (( /e"f )) {{ "g" }} ]]'
    rendered_output = html input
    expected_output = <<~HTML
      <figure>
        <a href="/e&quot;f"><img src="https://example.com/a.jpg?b=&quot;c&quot;&amp;d" alt="&quot;g&quot;"></a>
        <figcaption>&lt;script&gt;</figcaption>
      </figure>
    HTML

    expect(rendered_output).to eq expected_output
  end

  it 'escapes the title of a player' do
    input = '[[ https://vimeo.com/2696386 {{ "g" }} ]]'
    rendered_output = html input
    expected_output = 'title="&quot;g&quot;"'

    expect(rendered_output).to include expected_output
  end

  it 'is empty for something that isn’t an embed' do
    input = 'just words'
    rendered_output = html input
    expected_output = ''

    expect(rendered_output).to eq expected_output
  end
end
