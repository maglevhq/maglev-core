# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Maglev::Asset, type: :model do
  it 'has a valid factory' do
    expect(build(:asset)).to be_valid
  end

  describe 'Given we analyze the uploaded file' do
    let(:asset) { described_class.new }

    before do
      asset.file.attach(
        io: File.open(Rails.root.join('../fixtures/files/asset.jpg').to_s),
        filename: 'asset.jpg',
        content_type: 'image/jpeg'
      )
    end

    it 'sets the width and height of the image' do
      asset.save
      expect(asset.width).to eq 800
    end
  end

  describe 'Given limits on what an editor uploads' do
    let(:asset) { described_class.new }

    after do
      Maglev.config.asset_max_byte_size = 2_048_144
      Maglev.config.asset_content_types = nil
    end

    def attach(filename, content_type)
      asset.file.attach(io: File.open(Rails.root.join("../fixtures/files/#{filename}").to_s),
                        filename: filename, content_type: content_type)
    end

    it 'accepts an image up to the size allowed' do
      attach('asset.jpg', 'image/jpeg')
      Maglev.config.asset_max_byte_size = asset.file.byte_size
      expect(asset).to be_valid
    end

    it 'refuses an image larger than the size allowed' do
      attach('asset.jpg', 'image/jpeg')
      Maglev.config.asset_max_byte_size = asset.file.byte_size - 1
      expect(asset).not_to be_valid
      expect(asset.errors.details[:file]).to eq [{ error: :too_big }]
    end

    it 'accepts any size when there is no limit' do
      attach('asset.jpg', 'image/jpeg')
      Maglev.config.asset_max_byte_size = nil
      expect(asset).to be_valid
    end

    it 'refuses a file that is not an image when no types are given' do
      asset.file.attach(io: StringIO.new('%PDF-1.4'), filename: 'notes.pdf', content_type: 'application/pdf')
      expect(asset).not_to be_valid
      expect(asset.errors.details[:file]).to eq [{ error: :wrong_type }]
    end

    it 'refuses an image of a type not listed' do
      attach('logo.png', 'image/png')
      Maglev.config.asset_content_types = %w[image/jpeg]
      expect(asset).not_to be_valid
      expect(asset.errors.details[:file]).to eq [{ error: :wrong_type }]
    end

    it 'accepts an image of a type listed' do
      attach('logo.svg', 'image/svg+xml')
      Maglev.config.asset_content_types = %w[image/jpeg image/svg+xml]
      expect(asset).to be_valid
    end
  end

  describe '#to_param' do
    subject { build(:asset, id: 1, filename: 'Et voilà.jpg').to_param }

    it 'removes accents, dots from the filename' do
      expect(subject).to eq '1-et-voila.jpg'
    end
  end
end

# == Schema Information
#
# Table name: maglev_assets
#
#  id           :bigint           not null, primary key
#  byte_size    :integer
#  content_type :string
#  filename     :string
#  height       :integer
#  width        :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
