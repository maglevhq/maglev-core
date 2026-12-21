# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Uikit::Form::ImageFieldComponent, type: :component do
  let(:value) { { id: 1, url: '/assets/1-school.jpg', width: 800, height: 600, focal_x: '30', focal_y: '70' } }

  def render_field(**options)
    render_inline(described_class.new(name: 'section[image]', search_path: '/assets',
                                      options: { label: 'Image', value: value, spread_fields: true }, **options))
  end

  it 'keeps the focal point in inputs of its own, and asks for it on the image' do
    render_field(focal_point: { x_name: 'section[image][focal_x]', y_name: 'section[image][focal_y]',
                                x: '30', y: '70' })

    expect(page).to have_field('section[image][focal_x]', type: :hidden, with: '30')
    expect(page).to have_field('section[image][focal_y]', type: :hidden, with: '70')
    expect(page).to have_css('img[data-action*="click->uikit-form-image-field#setFocalPoint"]')
    expect(page).to have_css('[data-uikit-form-image-field-target=focalPointMarker]', visible: :all)
    expect(page).to have_text('Click the image to choose the part that stays in view when it is cropped.')
  end

  it 'has no focal point unless one is asked for' do
    render_field

    expect(page).to have_no_field('section[image][focal_x]', type: :hidden)
    expect(page).to have_no_css('img[data-action]')
    expect(page).to have_no_css('[data-uikit-form-image-field-target=focalPointMarker]', visible: :all)
    expect(page).to have_no_text('Click the image')
  end
end
