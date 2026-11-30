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
end
