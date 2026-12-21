# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Uikit::ImageLibrary::UploaderComponent, type: :component do
  after do
    Maglev.config.asset_max_byte_size = 2_048_144
    Maglev.config.asset_content_types = nil
  end

  def uploader
    with_controller_class(Maglev::Editor::AssetsController) do
      render_inline(described_class.new(create_path: '/assets', refresh_path: '/assets'))
    end
    page.find('[data-controller=uikit-image-library-uploader]')
  end

  it 'takes its size limit and types from the configuration' do
    Maglev.config.asset_max_byte_size = 20_971_520
    Maglev.config.asset_content_types = %w[image/jpeg image/svg+xml]

    expect(uploader['data-uikit-image-library-uploader-maxsize-value']).to eq '20971520'
    expect(uploader['data-uikit-image-library-uploader-accept-value']).to eq 'image/jpeg,image/svg+xml'
    expect(uploader['data-uikit-image-library-uploader-too-big-error-message-value']).to include('20 MB')
    expect(uploader['data-uikit-image-library-uploader-wrong-type-error-message-value'])
      .to eq 'Make sure each image is one of these types: JPEG and SVG.'
    expect(uploader).to have_css('input[type=file][accept="image/jpeg,image/svg+xml"]', visible: :all)
  end

  it 'accepts any image when no types are given' do
    expect(uploader).to have_css('input[type=file][accept="image/*"]', visible: :all)
  end
end
