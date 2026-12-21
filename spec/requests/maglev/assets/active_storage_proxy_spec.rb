# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Maglev::Assets::ActiveStorageProxyController' do
  let(:asset) { create(:asset) }

  it 'allows retrieval by id' do
    get "/maglev/assets/#{asset.id}/gibberish"
    expect(response.body).to eq(IO.binread(file_fixture('asset.jpg')))
    expect(response.headers['cache-control']).to match('max-age=3155695200, public')
    expect(response.headers['content-security-policy']).to be_nil
  end

  it 'serves an SVG as one, sandboxed' do
    svg = create(:asset, :svg)
    get "/maglev/assets/#{svg.id}/logo.svg"
    expect(response.media_type).to eq('image/svg+xml')
    expect(response.headers['content-security-policy']).to eq("default-src 'none'; style-src 'unsafe-inline'; sandbox")
  end
end
