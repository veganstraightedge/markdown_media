require "spec_helper"

RSpec.describe MarkdownMedia::Embed do
  let(:every_part) do
    described_class.new("[[ https://example.com/photo.jpg The march. (( https://example.com/may-day )) {{ A banner. }} ]]")
  end

  describe "the parts" do
    it "finds the URL" do
      expect(every_part.url).to eq("https://example.com/photo.jpg")
    end

    it "finds the caption" do
      expect(every_part.caption).to eq("The march.")
    end

    it "finds the link" do
      expect(every_part.link).to eq("https://example.com/may-day")
    end

    it "finds the alt text" do
      expect(every_part.alt).to eq("A banner.")
    end

    it "finds them in any order" do
      embed = described_class.new("[[ /photo.jpg {{ A banner. }} (( /may-day )) The march. ]]")

      expect([embed.url, embed.caption, embed.link, embed.alt]).to eq(["/photo.jpg", "The march.", "/may-day", "A banner."])
    end

    it "has nil for the ones that are missing" do
      embed = described_class.new("[[ https://example.com/photo.jpg ]]")

      expect([embed.caption, embed.link, embed.alt]).to eq([nil, nil, nil])
    end

    it "has empty alt text if the braces are empty" do
      expect(described_class.new("[[ https://example.com/divider.png {{ }} ]]").alt).to eq("")
    end

    it "keeps the formatting in the caption as typed" do
      embed = described_class.new("[[ /photo.jpg Photo by [Emma](/emma), **1917**. ]]")

      expect(embed.caption).to eq("Photo by [Emma](/emma), **1917**.")
    end

    it "doesn't take JavaScript as a link" do
      expect(described_class.new("[[ /photo.jpg (( javascript://x ))]]").link).to be_nil
    end
  end

  describe "#valid?" do
    it "is true for an embed without spaces inside the brackets" do
      expect(described_class.new("[[https://example.com/photo.jpg]]")).to be_valid
    end

    it "is false without a URL" do
      expect(described_class.new("[[ just words ]]")).not_to be_valid
    end

    it "is false in the middle of a sentence" do
      expect(described_class.new("See [[ https://example.com/photo.jpg ]] here.")).not_to be_valid
    end

    it "leaves all parts empty when false" do
      embed = described_class.new("just words")

      expect([embed.url, embed.caption, embed.link, embed.alt, embed.to_s]).to eq([nil, nil, nil, nil, ""])
    end
  end

  describe "#to_s" do
    it "puts the parts in order, with spaces between them" do
      embed = described_class.new("[[https://example.com/photo.jpg {{A banner.}} The march. ((/may-day))]]")

      expect(embed.to_s).to eq("[[ https://example.com/photo.jpg The march. (( /may-day )) {{ A banner. }} ]]")
    end

    it "keeps empty alt text" do
      expect(described_class.new("[[/divider.png {{}}]]").to_s).to eq("[[ /divider.png {{ }} ]]")
    end
  end
end
