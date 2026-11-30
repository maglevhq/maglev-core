# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Maglev::Editor::Settings::Text::RichtextComponent, type: :component do
  # As the theme's YAML gives it
  let(:definition) do
    hash = { id: 'body', label: 'Body', type: 'text', html: true, **options }
    Maglev::Section::Setting.build(hash.with_indifferent_access)
  end
  let(:instance) do
    described_class.new(definition: definition, value: '<p>Hello</p>', paths: { edit_link_path: '/links/edit' },
                        scope: { input: 'section', i18n: 'maglev.editor' })
  end

  subject { render_inline(instance) }

  context 'when the theme gives the setting tables' do
    let(:options) { { tables: true } }

    it 'lets the editor insert a table' do
      subject
      expect(page).to have_selector('[data-uikit-form-richtext-tables-value="true"]')
    end
  end

  context 'when the theme gives it none' do
    let(:options) { {} }

    it 'leaves tables out' do
      subject
      expect(page).to have_selector('[data-uikit-form-richtext-tables-value="false"]')
    end
  end
end
