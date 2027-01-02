require 'spec_helper'

RSpec.describe MarkdownMedia::Embed do
  let(:embed) { described_class.new input }
  let(:input) { '[[ https://example.com/photo.jpg The march. (( https://example.com/may-day )) {{ A banner. }} ]]' }

  describe 'the parts' do
    it 'finds the URL' do
      expect(embed.url).to eq 'https://example.com/photo.jpg'
    end

    it 'finds the caption' do
      expect(embed.caption).to eq 'The march.'
    end

    it 'finds the link' do
      expect(embed.link).to eq 'https://example.com/may-day'
    end

    it 'finds the alt text' do
      expect(embed.alt).to eq 'A banner.'
    end

    context 'with different order of parts' do
      let(:input) { '[[ /photo.jpg {{ A banner. }} (( /may-day )) The march. ]]' }

      it 'finds them in any order' do
        expect(embed.url).to     eq '/photo.jpg'
        expect(embed.caption).to eq 'The march.'
        expect(embed.link).to    eq '/may-day'
        expect(embed.alt).to     eq 'A banner.'
      end
    end

    context 'with only a URL' do
      let(:input) { '[[ https://example.com/photo.jpg ]]' }

      it 'has nil for the ones that are missing' do
        expect(embed.caption).to be_nil
        expect(embed.link).to be_nil
        expect(embed.alt).to be_nil
      end
    end

    context 'with empty curly braces' do
      let(:input) { '[[ https://example.com/divider.png {{ }} ]]' }

      it 'has empty alt text' do
        expect(embed.alt).to eq ''
      end
    end

    context 'with Markdown in caption input' do
      let(:input) { '[[ /photo.jpg Photo by [Emma](/emma), **1917**. ]]' }

      it 'keeps the formatting in the caption as typed' do
        expect(embed.caption).to eq 'Photo by [Emma](/emma), **1917**.'
      end
    end

    context 'with a javascript link' do
      let(:input) { '[[ /photo.jpg (( javascript://x ))]]' }

      it 'doesn’t take JavaScript as a link' do
        expect(embed.link).to be_nil
      end
    end
  end

  describe '#valid?' do
    context 'without spaces inside the brackets' do
      let(:input) { '[[https://example.com/photo.jpg]]' }

      it 'is true for an embed' do
        expect(embed).to be_valid
      end
    end

    context 'without a URL' do
      let(:input) { '[[ just words ]]' }

      it 'is false' do
        expect(embed).not_to be_valid
      end
    end

    context 'when in the middle of a sentence' do
      let(:input) { 'See [[ https://example.com/photo.jpg ]] here.' }

      it 'is false' do
        expect(embed).not_to be_valid
      end
    end

    context 'when just words' do
      let(:input) { 'just words' }

      it 'leaves all parts empty when false' do
        expect(embed.url).to     be_nil
        expect(embed.caption).to be_nil
        expect(embed.link).to    be_nil
        expect(embed.alt).to     be_nil
        expect(embed.to_s).to eq ''
      end
    end
  end

  describe '#to_s' do
    context 'with' do
      let(:input) { '[[https://example.com/photo.jpg {{A banner.}} The march. ((/may-day))]]' }

      it 'puts the parts in order, with spaces between them' do
        expect(embed.to_s).to eq '[[ https://example.com/photo.jpg The march. (( /may-day )) {{ A banner. }} ]]'
      end
    end

    context 'with empty braces' do
      let(:input) { '[[/divider.png {{}}]]' }

      it 'keeps empty alt text' do
        expect(embed.to_s).to eq '[[ /divider.png {{ }} ]]'
      end
    end
  end
end
