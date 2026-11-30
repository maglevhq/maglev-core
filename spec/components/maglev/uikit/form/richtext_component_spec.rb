# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Maglev::Uikit::Form::RichtextComponent, type: :component do
  let(:options) { {} }

  subject { render_inline(described_class.new(label: 'Text', name: 'section[text]', options: options)) }

  context 'without tables' do
    it 'leaves tables out of the editor and its toolbar' do
      subject
      expect(page).to have_selector('[data-uikit-form-richtext-tables-value="false"]')
      expect(page).not_to have_button('Insert a table')
    end
  end

  context 'with tables' do
    let(:options) { { tables: true } }

    it 'lets the editor insert a table' do
      subject
      expect(page).to have_selector('[data-uikit-form-richtext-tables-value="true"]')
      expect(page).to have_button('Insert a table')
    end

    it 'hides the buttons that act on a table until the cursor is in one' do
      subject
      %w[add_row add_column delete_row delete_column delete_table].each do |key|
        label = I18n.t("maglev.uikit.form.richtext.#{key}")
        selector = "button.hidden[data-uikit-form-richtext-target='tableButton'][aria-label='#{label}']"
        expect(page).to have_selector(selector)
      end
    end
  end

  context 'with tables in a text of line breaks' do
    let(:options) { { tables: true, line_break: true } }

    it 'leaves tables out, since a table holds paragraphs' do
      subject
      expect(page).to have_selector('[data-uikit-form-richtext-tables-value="false"]')
      expect(page).not_to have_button('Insert a table')
    end
  end

  context 'without formats' do
    it 'offers every format' do
      subject
      %w[bold italic underline strikethrough superscript link unlink unordered_list ordered_list].each do |name|
        expect(page).to have_selector("button[data-name='#{name}']")
      end
      %w[heading_2 heading_3 heading_4 blockquote code_block].each do |name|
        expect(page).to have_selector("[data-block-button-name='#{name}']")
      end
      expect(page).to have_selector(%([data-uikit-form-richtext-formats-value='#{described_class::FORMATS.to_json}']))
    end
  end

  context 'with formats' do
    let(:options) { { formats: %w[bold link ordered_list heading_3 sparkle] } }

    it 'offers only those, of the formats there are' do
      subject
      formats = %w[bold link ordered_list heading_3].to_json
      expect(page).to have_selector("[data-uikit-form-richtext-formats-value='#{formats}']")
      %w[bold link unlink ordered_list].each { |name| expect(page).to have_selector("button[data-name='#{name}']") }
      %w[italic underline strikethrough superscript unordered_list].each do |name|
        expect(page).not_to have_selector("button[data-name='#{name}']")
      end
      expect(page).to have_selector("[data-block-button-name='paragraph']")
      expect(page).to have_selector("[data-block-button-name='heading_3']")
      %w[heading_2 heading_4 blockquote code_block].each do |name|
        expect(page).not_to have_selector("[data-block-button-name='#{name}']")
      end
    end
  end

  context 'with formats of no marks, lists or blocks' do
    let(:options) { { formats: [] } }

    it 'leaves their buttons out' do
      subject
      expect(page).not_to have_selector('button[data-name]')
      expect(page).not_to have_selector('[data-uikit-form-richtext-target="blockButton"]')
      expect(page).to have_selector('.sticky > div', count: 0)
    end
  end

  context 'with formats in a text of line breaks' do
    let(:options) { { formats: %w[bold unordered_list heading_3], line_break: true } }

    it 'leaves out lists and blocks, which hold paragraphs' do
      subject
      expect(page).to have_selector("button[data-name='bold']")
      expect(page).not_to have_selector("button[data-name='unordered_list']")
      expect(page).not_to have_selector('[data-uikit-form-richtext-target="blockButton"]')
    end
  end
end
